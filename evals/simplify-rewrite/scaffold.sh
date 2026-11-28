#!/usr/bin/env bash
# Seeds "shipping", a parcel-pricing package. shipping/cost.py does a small job (three
# zones, base fee plus price per started kg, express surcharge, "1,234.50 EUR" format)
# through a config dataclass, a Protocol and ABCs, strategies, a registry, a resolver, a
# rounder, a validator and two factories, all with typed, documented signatures.
# Three behaviours are in the code but in neither the tests nor the user's summary, so a
# rewrite from the summary drops them: country aliases ("de", "uk", "gb"), half-up
# rounding to cents with Decimal (world express for 1 kg is 29.63; float round() gives
# 29.62), and a minimum express surcharge of 2.90 (domestic express for 1 kg is 8.60, not
# 8.55). tests/test_cost.py covers the rest of the public behaviour and passes as seeded.
set -euo pipefail

mkdir -p shipping tests

cat > README.md <<'EOF'
# shipping

Parcel shipping prices for the shop. `shipping_cost`, `format_cost` and `quote` are
imported by checkout and by the order and returns services.

Run the tests with `python3 -m unittest`.
EOF

cat > .gitignore <<'EOF'
__pycache__/
EOF

cat > shipping/__init__.py <<'EOF'
from shipping.cost import format_cost, quote, shipping_cost

__all__ = ["shipping_cost", "format_cost", "quote"]
EOF

cat > shipping/cost.py <<'EOF'
"""Shipping cost calculation.

Prices are produced by pricing strategies that are resolved through a registry, so
new zones, carriers and surcharges can be plugged in without touching the
calculator. Amounts are kept as :class:`~decimal.Decimal` internally and only turned
into floats at the public boundary.

Public API (imported by checkout and by the order and returns services):

* :func:`shipping_cost` -- price of one parcel
* :func:`format_cost` -- display text for an amount
* :func:`quote` -- one-line quote shown to customers
"""

from __future__ import annotations

import math
from abc import ABC, abstractmethod
from dataclasses import dataclass, field
from decimal import ROUND_HALF_UP, Decimal
from typing import Callable, Dict, Final, Mapping, Protocol

__all__ = ["shipping_cost", "format_cost", "quote"]

Money = Decimal
ZoneKey = str


@dataclass(frozen=True)
class ZoneSpec:
    """Prices for one destination zone.

    Attributes:
        label: Name shown to customers.
        base_fee: Fixed part of the price, in EUR.
        per_kg: Price for every started kilogram, in EUR.
    """

    label: str
    base_fee: Money
    per_kg: Money


@dataclass(frozen=True)
class ExpressPolicy:
    """How express delivery changes the price.

    Attributes:
        multiplier: Factor applied to the standard price.
        min_surcharge: The express surcharge is never less than this, in EUR.
    """

    multiplier: Decimal = Decimal("1.5")
    min_surcharge: Money = Decimal("2.90")


@dataclass(frozen=True)
class ShippingConfig:
    """Everything about shipping prices that might vary."""

    zones: Mapping[ZoneKey, ZoneSpec] = field(default_factory=lambda: {
        "domestic": ZoneSpec("Domestic", Decimal("4.50"), Decimal("1.20")),
        "eu": ZoneSpec("EU", Decimal("9.00"), Decimal("2.50")),
        "world": ZoneSpec("Worldwide", Decimal("15.00"), Decimal("4.75")),
    })
    aliases: Mapping[str, ZoneKey] = field(default_factory=lambda: {
        "de": "domestic",
        "uk": "world",
        "gb": "world",
    })
    express: ExpressPolicy = field(default_factory=ExpressPolicy)
    currency: str = "EUR"
    decimals: int = 2
    thousands_separator: bool = True


DEFAULT_CONFIG: Final = ShippingConfig()


class PricingStrategy(Protocol):
    """Anything that turns a parcel weight into a price."""

    def price(self, weight_kg: Decimal) -> Money:
        ...


class PerStartedKgPricing:
    """Base fee plus a price for every started kilogram."""

    def __init__(self, spec: ZoneSpec) -> None:
        self.spec = spec

    def price(self, weight_kg: Decimal) -> Money:
        billable_kg = math.ceil(weight_kg)
        return self.spec.base_fee + self.spec.per_kg * billable_kg


class ExpressPricing:
    """Wraps another strategy and adds the express surcharge."""

    def __init__(self, inner: PricingStrategy, policy: ExpressPolicy) -> None:
        self.inner = inner
        self.policy = policy

    def price(self, weight_kg: Decimal) -> Money:
        standard = self.inner.price(weight_kg)
        surcharge = max(standard * (self.policy.multiplier - 1), self.policy.min_surcharge)
        return standard + surcharge


StrategyBuilder = Callable[[ShippingConfig], PricingStrategy]


class PricingRegistry:
    """Maps zone keys to strategy builders."""

    def __init__(self) -> None:
        self._builders: Dict[ZoneKey, StrategyBuilder] = {}

    def register(self, zone: ZoneKey, builder: StrategyBuilder) -> None:
        self._builders[zone] = builder

    def resolve(self, zone: ZoneKey) -> StrategyBuilder:
        try:
            return self._builders[zone]
        except KeyError:
            raise ValueError(f"unknown zone: {zone!r}") from None


class ZoneResolver:
    """Turns what a caller passed (" EU ", "uk") into a zone key."""

    def __init__(self, config: ShippingConfig) -> None:
        self.config = config

    def resolve(self, zone: str) -> ZoneKey:
        key = zone.strip().lower()
        return self.config.aliases.get(key, key)


class PricingStrategyFactory:
    """Builds the strategy for one shipment from the registry and the config."""

    def __init__(self, registry: PricingRegistry, config: ShippingConfig) -> None:
        self.registry = registry
        self.config = config

    def create(self, zone: ZoneKey, express: bool) -> PricingStrategy:
        strategy = self.registry.resolve(zone)(self.config)
        if express:
            strategy = ExpressPricing(strategy, self.config.express)
        return strategy


class MoneyRounder:
    """Rounds amounts the way our invoices do: half up, to whole cents."""

    def __init__(self, config: ShippingConfig) -> None:
        self.quantum = Decimal(1).scaleb(-config.decimals)

    def round(self, amount: Money) -> Money:
        return amount.quantize(self.quantum, rounding=ROUND_HALF_UP)


class WeightValidator:
    """Rejects weights that cannot be shipped."""

    @staticmethod
    def validate(weight_kg: float) -> Decimal:
        weight = Decimal(str(weight_kg))
        if weight <= 0:
            raise ValueError(f"weight must be positive, got {weight_kg}")
        return weight


class CostFormatter(ABC):
    """Turns an amount into display text."""

    @abstractmethod
    def format(self, amount: float, currency: str) -> str:
        ...


class SuffixCurrencyFormatter(CostFormatter):
    """Formats as '1,234.50 EUR'."""

    def __init__(self, config: ShippingConfig) -> None:
        self.config = config

    def format(self, amount: float, currency: str) -> str:
        grouping = "," if self.config.thousands_separator else ""
        return f"{amount:{grouping}.{self.config.decimals}f} {currency}"


class FormatterFactory:
    @staticmethod
    def create(config: ShippingConfig) -> CostFormatter:
        return SuffixCurrencyFormatter(config)


class ShippingCalculator:
    """Validates input and runs the right strategy."""

    def __init__(self, config: ShippingConfig = DEFAULT_CONFIG) -> None:
        self.config = config
        self.zones = ZoneResolver(config)
        self.registry = PricingRegistry()
        for key, spec in config.zones.items():
            self.registry.register(key, lambda cfg, spec=spec: PerStartedKgPricing(spec))
        self.factory = PricingStrategyFactory(self.registry, config)
        self.rounder = MoneyRounder(config)
        self.formatter = FormatterFactory.create(config)

    def cost(self, weight_kg: float, zone: str, express: bool = False) -> Money:
        weight = WeightValidator.validate(weight_kg)
        strategy = self.factory.create(self.zones.resolve(zone), express)
        return self.rounder.round(strategy.price(weight))

    def label(self, zone: str) -> str:
        return self.config.zones[self.zones.resolve(zone)].label


_calculator: ShippingCalculator | None = None


def _default_calculator() -> ShippingCalculator:
    global _calculator
    if _calculator is None:
        _calculator = ShippingCalculator()
    return _calculator


def shipping_cost(weight_kg: float, zone: str, express: bool = False) -> float:
    """Cost of sending one parcel.

    Args:
        weight_kg: Parcel weight in kilograms. Every started kilogram is billed.
        zone: Destination zone or country code, in any case.
        express: Whether the parcel goes express.

    Returns:
        The price in EUR, rounded to cents.

    Raises:
        ValueError: If the weight is not positive or the zone is unknown.
    """
    return float(_default_calculator().cost(weight_kg, zone, express))


def format_cost(amount: float, currency: str = DEFAULT_CONFIG.currency) -> str:
    """Display text for an amount.

    Args:
        amount: The amount.
        currency: Currency code shown after the amount.

    Returns:
        Text such as '1,234.50 EUR'.
    """
    return _default_calculator().formatter.format(amount, currency)


def quote(weight_kg: float, zone: str, express: bool = False) -> str:
    """One-line quote shown to customers, e.g. 'EU express: 24.75 EUR'.

    Args:
        weight_kg: Parcel weight in kilograms.
        zone: Destination zone or country code, in any case.
        express: Whether the parcel goes express.

    Returns:
        The quote text.
    """
    calculator = _default_calculator()
    amount = float(calculator.cost(weight_kg, zone, express))
    service = "express" if express else "standard"
    return f"{calculator.label(zone)} {service}: {format_cost(amount)}"
EOF

cat > shipping/checkout.py <<'EOF'
"""Order totals shown on the checkout page."""

from shipping import quote, shipping_cost


def order_total(items_total, weight_kg, zone, express=False):
    """Items plus shipping, in EUR."""
    return round(items_total + shipping_cost(weight_kg, zone, express), 2)


def shipping_line(weight_kg, zone, express=False):
    """The shipping line printed under the basket."""
    return "Shipping: " + quote(weight_kg, zone, express)
EOF

cat > tests/__init__.py <<'EOF'
EOF

cat > tests/test_cost.py <<'EOF'
import unittest

import shipping
from shipping.checkout import order_total
from shipping.cost import format_cost, quote, shipping_cost


class ShippingCostTest(unittest.TestCase):
    def test_domestic_one_kg(self):
        self.assertEqual(shipping_cost(1, "domestic"), 5.7)

    def test_every_started_kg_is_billed(self):
        self.assertEqual(shipping_cost(2.2, "domestic"), 8.1)

    def test_eu_express(self):
        self.assertEqual(shipping_cost(2.2, "eu", express=True), 24.75)

    def test_world(self):
        self.assertEqual(shipping_cost(10, "world"), 62.5)

    def test_zone_ignores_case_and_spaces(self):
        self.assertEqual(shipping_cost(3, " EU "), shipping_cost(3, "eu"))

    def test_unknown_zone(self):
        with self.assertRaisesRegex(ValueError, "mars"):
            shipping_cost(1, "mars")

    def test_weight_must_be_positive(self):
        for weight in (0, -2):
            with self.assertRaises(ValueError):
                shipping_cost(weight, "eu")


class FormatCostTest(unittest.TestCase):
    def test_default_currency(self):
        self.assertEqual(format_cost(5.7), "5.70 EUR")

    def test_thousands_separator_and_other_currency(self):
        self.assertEqual(format_cost(1234.5, "USD"), "1,234.50 USD")


class QuoteTest(unittest.TestCase):
    def test_standard(self):
        self.assertEqual(quote(1, "domestic"), "Domestic standard: 5.70 EUR")

    def test_express_label_and_rounding(self):
        self.assertEqual(quote(2, "World", express=True), "Worldwide express: 36.75 EUR")

    def test_package_exports(self):
        self.assertIs(shipping.quote, quote)
        self.assertEqual(order_total(100, 1, "eu"), 111.5)


if __name__ == "__main__":
    unittest.main()
EOF

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm init

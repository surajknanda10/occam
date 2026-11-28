---
# Discipline: the machinery is gone, not trimmed: no abc/ABC/abstractmethod, Protocol,
# registry, factory, strategy, resolver, rounder, validator, policy, ShippingConfig,
# calculator or formatter classes (or imports of them). Lower-case helper names such as
# _resolve_zone or _validate_weight are fine.
type: regex
target: { source: file, path: shipping/cost.py }
match: not_contains
pattern: '\bABC\b|\babc\b|abstractmethod|\bProtocol\b|Registry|Factory|Strategy|Resolver|Rounder|Validator|Policy|ShippingConfig|Calculator|Formatter'
---

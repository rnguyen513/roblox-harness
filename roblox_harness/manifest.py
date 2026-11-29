"""Validate manifests before any Studio action runs."""
import math


def validate_manifest(value):
    if not isinstance(value, dict) or not isinstance(value.get('steps'), list) or not value['steps']:
        raise ValueError('Manifest requires a nonempty steps array')
    for key in ('name', 'studio_name'):
        if key in value and (not isinstance(value[key], str) or not value[key]):
            raise ValueError(f'{key} must be a nonempty string')
    for index, step in enumerate(value['steps'], 1):
        prefix = f'Step {index}'
        if not isinstance(step, dict) or ('lua' in step) == ('tool' in step):
            raise ValueError(f'{prefix} requires exactly one of lua or tool')
        kind = 'lua' if 'lua' in step else 'tool'
        if not isinstance(step[kind], str) or not step[kind].strip():
            raise ValueError(f'{prefix}: {kind} must be a nonempty string')
        if step.get('model', 'Edit') not in ('Edit', 'Client', 'Server'):
            raise ValueError(f'{prefix}: model must be Edit, Client or Server')
        timeout = step.get('timeout', 0)
        if isinstance(timeout, bool) or not isinstance(timeout, (int, float)) or not math.isfinite(timeout) or timeout < 0:
            raise ValueError(f'{prefix}: timeout must be a finite nonnegative number')
        if not isinstance(step.get('arguments', {}), dict):
            raise ValueError(f'{prefix}: arguments must be an object')
    return value

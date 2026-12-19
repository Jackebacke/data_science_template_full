import pytest

from module_name import config  # noqa: F401


def test_code_is_tested():
    assert True


def test_package_imports():
    """Verify the package can be imported."""
    assert config is not None

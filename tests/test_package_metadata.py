from importlib.metadata import version

import contextdb


def test_package_version_matches_distribution_metadata():
    assert contextdb.__version__ == version("pageindex-condb")

\ Add host regressions to a private compute image; used by tests/image.f.
s" tests/compute-image.f" extend

\ The oracle replaces this destination with its private temporary path.
s" compute-oracle" rebuild


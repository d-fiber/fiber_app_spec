# Contributing to fiber_app_spec

Every change reaches `main` through a pull request whose last CI job, **CI passed**, must pass.

While the repository variable `CI_MODE` is `light`, a pull request from this repository runs only the format, the
analysis, the version check, the title and the commits; every push to `main` and every night still run the full CI, a
failure there opens the issue labeled `ci-main-broken`, and only a full run of `main` releases. Set `CI_MODE` to `full`,
or delete it, to run the full CI on every pull request again; pull requests from forks always run it.

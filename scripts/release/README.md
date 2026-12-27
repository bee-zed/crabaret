# Making a release

GitHub builds everything except the Android apps, whose signing key never leaves its owner's computer. Nothing is published before a person does that.

1. Set the version in `crabaret-server` (`Cargo.toml` and `android/app/build.gradle`) and in `crabaret-android`. All three apps need the same version code. Push.
2. Here: `scripts/pin.sh`, look at the change, commit, push.
3. Build and sign the apps, and put them into one folder as `crabaret-<version>.apk`, `crabaret-server-<version>-arm64.apk` and `crabaret-server-<version>-arm32.apk`.
4. `scripts/release/start.sh <version> <folder>` makes a draft with the apps in it and starts the workflow **Release files** (about 20 minutes).
5. The workflow checks the apps (name, version, processor, signature), builds the packages and the container images from the pinned submodules, tries them, and fills the draft. It also writes `SHA256SUMS` and `latest.json`.
6. Read the draft, write its text, and publish it. GitHub then makes the tag, on the commit that `start.sh` was started from.
7. Only when the container image should be public: start **Push the container image** with the version and the number of the run from step 4, within 14 days. Treat this as publishing: look at the visibility of the package on GitHub right after the first time.

A trial: give `start.sh` another draft name as the third word, such as `v0.3.0-test`. Then apps with another signature are accepted. Delete that draft afterwards.

**If a part is private,** GitHub does not let this repository read it. `start.sh` then puts that part's sources into the draft, the workflow makes sure that they are exactly the pinned commit, and takes them out again at the end.

**If a run fails,** nothing in the draft has changed. Correct it and start again. "Re-run failed jobs" works for a day, because what the jobs hand to each other is kept that long.

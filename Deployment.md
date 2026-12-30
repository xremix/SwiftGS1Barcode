# Deployment Steps

The library is distributed with the Swift Package Manager, a release is a git tag:

- Run Unit Tests using `swift test`
- Update `MARKETING_VERSION` in the Xcode project
- Push Code to Git and wait for the CI
- Create Release on Git
  - `git tag -a 1.0.1 -m "1.0.1"`
  - `git push origin 1.0.1`

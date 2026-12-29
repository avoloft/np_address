# Contributing to `np_address`

Thank you for helping improve `np_address`! Whether it's a data correction, bug fix, or new feature, contributions are welcome.

## Development Setup

1. Fork and clone the repository.
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run static analysis and tests before and after your changes:
   ```bash
   dart analyze
   flutter test
   ```

## Reporting Data Corrections

If you spot a misspelled English or Nepali (नेपाली) name, a wrong District/Province mapping, or an updated Local Level:
- Open an issue using the **Data Correction** template, or
- Submit a pull request with the official reference (e.g., Ministry of Federal Affairs and General Administration / MoFAGA).

## Pull Request Guidelines

- Keep PRs focused and include tests for new behavior or bug fixes.
- Ensure `dart analyze` reports zero issues and `flutter test` passes.
- Update `README.md` or dartdoc comments if you change public APIs.

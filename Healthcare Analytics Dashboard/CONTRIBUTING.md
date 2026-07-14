# Contributing to Healthcare Analytics Dashboard

Thank you for your interest in contributing to this project! To maintain a high standard of quality, please review the following guidelines before making a contribution.

## Code of Conduct

By participating in this project, you agree to abide by our [Code of Conduct](CODE_OF_CONDUCT.md).

## How Can I Contribute?

### 1. Reporting Bugs
*   Search the existing issues to ensure the bug hasn't already been reported.
*   If not, open a new issue using our **Bug Report Template**.
*   Provide a clear summary, reproduction steps, expected behavior, and screenshots where possible.

### 2. Suggesting Features
*   Open an issue using the **Feature Request Template**.
*   Explain the business value, target audience, and proposed design of the feature.

### 3. Submitting Pull Requests (PRs)
*   Fork the repository and create a new feature branch from `main`:
    `git checkout -b feature/your-feature-name`
*   Ensure your Python code conforms to PEP 8 standards.
*   Ensure all SQL queries are tested and syntax-valid.
*   Include descriptive commit messages following the [Conventional Commits](https://www.conventionalcommits.org/) specification (e.g., `feat: add readmission metric` or `fix: resolve divide-by-zero in DAX`).
*   Open the PR against the `main` branch of this repository using our **Pull Request Template**.

## Testing locally
Before submitting your changes, verify that the scripts run successfully:
```bash
python python/data_cleaning.py
python python/feature_engineering.py
```
Verify that no errors are outputted to the `etl_pipeline.log` file.

# Contributing to HR Analytics Dashboard

First off, thank you for taking the time to contribute! Contributions from the open-source community help improve data validation, pipeline efficiency, and dashboard layouts.

---

## 🛠️ How Can I Contribute?

### 1. Reporting Bugs
*   Search existing issues to verify that the bug hasn't already been reported.
*   If it's new, open an issue using the **Bug Report Template**.
*   Include clear steps to reproduce the issue, what environment you are running, and sample logs if applicable.

### 2. Suggesting Enhancements / Visual Additions
*   For major structural shifts (like integrating a Python machine learning prediction model), open an issue using the **Feature Request Template** to discuss the design first.
*   For small fixes (updating styling or fixing typos), feel free to open a Pull Request directly.

### 3. Submitting Pull Requests (PRs)
1.  **Fork the repository** and create your branch from `main`:
    ```bash
    git checkout -b feature/your-feature-name
    ```
2.  **Install dependencies**:
    ```bash
    pip install -r requirements.txt
    ```
3.  **Implement your changes** and test thoroughly:
    *   Python changes: Ensure formatting follows standard linting styles.
    *   SQL changes: Ensure queries execute cleanly in SQL Server.
4.  **Commit your changes** using professional, descriptive messages following the [Conventional Commits guidelines](#-commit-message-guidelines).
5.  **Push to your fork** and submit a PR to our `main` branch.

---

## 📝 Commit Message Guidelines

We follow the **Conventional Commits** specification to keep git logs clear and readable:

*   `feat`: A new feature (e.g., `feat(etl): add monthly tenure group bins`)
*   `fix`: A bug fix (e.g., `fix(sql): correct division-by-zero check in attrition rates`)
*   `docs`: Documentation changes only (e.g., `docs(readme): add RLS configuration details`)
*   `style`: Code styling changes that do not affect function (formatting, spaces, semi-colons)
*   `refactor`: Code changes that neither fix a bug nor add a feature
*   `chore`: Tool adjustments, repository setup, or dependency updates (e.g., `chore: add .gitignore and LICENSE`)

---

## 🎨 Development Guidelines

### Python (ETL & EDA):
*   Follow **PEP 8** style guidelines.
*   Always implement error handling (`try-except` blocks) and logger calls for file/data operations.

### SQL Server (T-SQL):
*   Capitalize all SQL keywords (e.g., `SELECT`, `FROM`, `WHERE`, `JOIN`, `DENSE_RANK()`).
*   Verify your script executes cleanly from top-to-bottom on a blank schema.

### Power BI:
*   Store all computed metrics inside the `_HR Metrics` table.
*   Do not use implicit measures; write explicit DAX code using the `DIVIDE` function for ratios.

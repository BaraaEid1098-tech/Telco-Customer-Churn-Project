# RetenScope web frontend

Run the stack from the repository root.

```bash
docker compose up --build -d
```

Open [RetenScope](http://localhost:8081) and sign in or create an analyst account. The dashboard, customer records, predictions and SHAP explanations, CSV imports, campaigns, outcomes, and model reports use the live API.

For local frontend development, start the API on port 8080 and serve these files from port 5500.

```bash
python -m http.server 5500 --directory newFrontend
```

The Compose UI and Railway hybrid deployment use the API on the same origin. A static host can serve the HTML, JS, CSS, and `assets/` from this directory. For a static host, expand **API connection** on the sign-in page, enter the deployed HTTPS API base URL, and add the site's origin to the API's `CORS_ALLOWED_ORIGINS`. The address is also editable in **Settings**.

The original student submission and presentation references are in [SUBMISSION_SCOPE.md](SUBMISSION_SCOPE.md), [FIGMA_FRONTEND_VIVA_AR.md](FIGMA_FRONTEND_VIVA_AR.md), and [STUDENT_GUIDE_AR.md](STUDENT_GUIDE_AR.md).

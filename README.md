# devops-ci-app

Учебное Flask-приложение для практической работы № 10.

CI: Pylint → pytest → Docker build → smoke-test → GHCR.
Публикация образа выполняется только из `main`. В Pull Request выполняются проверки без push.

- health endpoint: `/health`;
- образ: `ghcr.io/khartsii/devops-ci-app`;
- основной workflow: `.github/workflows/ci.yml`.

## Архитектура

Задание image выполняется на `ubuntu-24.04-arm`: опубликованный образ
`linux/arm64` проверяется на учебной Ubuntu VM на Apple Silicon.
Образы ранних запусков на `ubuntu-latest` имеют архитектуру `linux/amd64`
и сохранены под соответствующими SHA-тегами.

Для Gunicorn 26.2.0 создаётся домашний каталог системного пользователя app;
процесс по-прежнему запускается через `USER app`, без root.

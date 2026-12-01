# xrwvm-fullstack_developer_capstone

## Project: Best Cars Dealership — Full Stack Application Development Capstone

A national car dealership web application where users can browse dealerships across the US, filter them by state, view dealer details and reviews, and post reviews after signing in.

### Features
- Static **About Us** and **Contact Us** pages
- User management: **sign up**, **login** and **logout** (Django + React)
- **Dealers** list with filter by state, **dealer details** page with reviews
- **Post Review** page for logged-in users
- **Sentiment analysis** of reviews (Flask + NLTK microservice on IBM Code Engine)
- Car makes and models managed with **Django models** and the Django admin site

### Architecture
- **Django** (`server/`) — web app, user management, proxy services, car models
- **React** (`server/frontend/`) — login, register, dealers, dealer details and post review pages
- **Node.js + Express + MongoDB** (`server/database/`) — dealers and reviews API, run with Docker Compose
- **Flask sentiment analyzer** (`server/djangoapp/microservices/`) — deployed on IBM Cloud Code Engine
- **CI/CD** with GitHub Actions (`.github/workflows/main.yml`) — lints Python and JavaScript
- **Kubernetes** deployment (`server/Dockerfile`, `server/entrypoint.sh`, `server/deployment.yaml`)

### Run locally
```bash
# 1. Dealers/reviews API
cd server/database && docker build . -t nodeapp && docker-compose up -d
# 2. Sentiment analyzer
cd server/djangoapp/microservices && python3 -m flask run --port 5050
# 3. React front end
cd server/frontend && npm install && npm run build
# 4. Django
cd server && pip install -r requirements.txt && python3 manage.py migrate && python3 manage.py runserver
```

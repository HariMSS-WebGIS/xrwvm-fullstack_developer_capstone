#!/bin/bash
# Starts the whole app in the Codespace and saves the outputs needed for the submission.
ROOT=/workspaces/xrwvm-fullstack_developer_capstone
OUT=$ROOT/outputs; mkdir -p $OUT
cd $ROOT/server

echo "1/6 Starting MongoDB + dealers API (Docker)..."
cd database
docker build -q . -t nodeapp >/dev/null
docker compose up -d >/dev/null 2>&1 || docker-compose up -d >/dev/null 2>&1
cd ..

echo "2/6 Starting sentiment analyzer on port 5050..."
pip install -q flask nltk requests >/dev/null 2>&1
mkdir -p ~/nltk_data/sentiment && cp djangoapp/microservices/sentiment/vader_lexicon.zip ~/nltk_data/sentiment/
pkill -f "port 5050" >/dev/null 2>&1
(cd djangoapp/microservices && nohup python3 -m flask --app app run --port 5050 > /tmp/sentiment.log 2>&1 &)

echo "3/6 Building React front end (2-3 min)..."
(cd frontend && npm install --silent >/dev/null 2>&1 && npm run build >/dev/null 2>&1)

echo "4/6 Preparing Django (migrations + superuser root / Admin@123)..."
pip install -q -r requirements.txt >/dev/null 2>&1
python3 manage.py migrate --noinput >/dev/null 2>&1
DJANGO_SUPERUSER_PASSWORD=Admin@123 python3 manage.py createsuperuser --noinput --username root --email root@example.com >/dev/null 2>&1
pkill -f "manage.py runserver" >/dev/null 2>&1
nohup python3 manage.py runserver 0.0.0.0:8000 > /tmp/django.log 2>&1 &
sleep 12
{ echo "\$ python3 manage.py runserver"; cat /tmp/django.log; } > $OUT/django_server

echo "5/6 Running the API calls..."
J=/tmp/cookies.txt; rm -f $J
run() { local f=$1; shift; { echo "\$ $*"; eval "$@"; echo; } > "$OUT/$f" 2>&1; }
run loginuser "curl -s -c $J -X POST http://localhost:8000/djangoapp/login -H 'Content-Type: application/json' -d '{\"userName\":\"root\",\"password\":\"Admin@123\"}'"
run logoutuser "curl -s -b $J http://localhost:8000/djangoapp/logout"
run getdealerreviews "curl -s http://localhost:3030/fetchReviews/dealer/29"
run getalldealers "curl -s http://localhost:3030/fetchDealers"
run getdealerbyid "curl -s http://localhost:3030/fetchDealer/3"
run getdealersbyState "curl -s http://localhost:3030/fetchDealers/Kansas"
run getallcarmakes "curl -s http://localhost:8000/djangoapp/get_cars"
run analyzereview "curl -s http://localhost:5050/analyze/Fantastic%20services"

echo "6/6 Waiting for the GitHub Actions lint workflow..."
cd $ROOT
sleep 20
RUN_ID=$(gh run list --workflow main.yml --limit 1 --json databaseId -q '.[0].databaseId' 2>/dev/null)
if [ -n "$RUN_ID" ]; then
  gh run watch "$RUN_ID" --exit-status >/dev/null 2>&1
  { echo "\$ gh run view $RUN_ID"; gh run view "$RUN_ID"; for JOB in $(gh run view "$RUN_ID" --json jobs -q '.jobs[].databaseId'); do echo; echo "\$ gh run view --job $JOB"; gh run view --job "$JOB"; done; } > "$OUT/CI-CD" 2>&1
else
  echo "Could not find the workflow run" > "$OUT/CI-CD"
fi

clear
for f in django_server loginuser logoutuser getdealerreviews getalldealers getdealerbyid getdealersbyState getallcarmakes analyzereview CI-CD; do
  echo "===== $f ====="; head -c 3000 "$OUT/$f"; echo; echo
done
echo "App is running on port 8000 (open it from the PORTS tab). Admin login: root / Admin@123"

#!/bin/sh

BATCH_SIZE=${2:-1000} # fallback to default: 1000
THREADS=${1:-1}
for ES_INDEX in "http-log" "docker-log"
do
  case "$ES_INDEX" in
    http-log) DECRYPTED_SUBDIR="http" ;;
    docker-log) DECRYPTED_SUBDIR="docker" ;;
  esac

  echo
  echo "Going to import logs in Elasticsearch index $ES_INDEX (batch size $BATCH_SIZE) (parallel $THREADS)"

  python3 ./import-logs.py "" "" 'http://elasticsearch:9200' "$ES_INDEX" $BATCH_SIZE $THREADS /project/data/decrypted/$DECRYPTED_SUBDIR/*
done

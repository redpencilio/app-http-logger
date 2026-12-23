#!/bin/sh

export GNUPGHOME="/root/.gnupg/"
mkdir -p /root/.gnupg/
chmod go-rwx /root/.gnupg/
echo "auto-expand-secmem 0x30000" > /root/.gnupg/gpg-agent.conf

RECIPIENT=$1
PASSPHRASE=$4

if ["$PASSPHRASE" -eq ""]
then
   echo ""
   echo -n "Enter key passphrase: "
   read -r -s PASSPHRASE
   echo ""
fi

# Add the key and unlock it
echo "$PASSPHRASE" | gpg --batch --import --pinentry-mode loopback /project/keys/gpg.key

BATCH_SIZE=${3:-1000} # fallback to default: 1000
THREADS=${2:-1}
for ES_INDEX in "http-log" "docker-log"
do
  case "$ES_INDEX" in
    http-log) ENCRYPTED_SUBDIR="http" ;;
    docker-log) ENCRYPTED_SUBDIR="docker" ;;
  esac

  echo "Going to import logs in Elasticsearch index $ES_INDEX (batch size $BATCH_SIZE) (parallel $THREADS)"

  python3 ./import-logs.py "$RECIPIENT" "$PASSPHRASE" 'http://elasticsearch:9200' "$ES_INDEX" $BATCH_SIZE $THREADS /project/data/encrypted/$ENCRYPTED_SUBDIR/*
done

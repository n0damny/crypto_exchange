#!/bin/bash
set -e

# Проверяем существует ли база данных, если нет - создаем
if [ ! -f db/development.sqlite3 ]; then
  echo "Setting up database..."
  bundle exec rails db:create
  bundle exec rails db:migrate

  # Инициализируем кошелек
  echo "Initializing wallet..."
#  bundle exec rails runner "ApplicationWallet.instance"
fi

bundle exec rails s -b 0.0.0.0 -p 3003
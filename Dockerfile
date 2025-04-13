FROM ruby:3.3.6-alpine

RUN apk add --update --no-cache \
    build-base \
    git \
    nodejs \
    yarn \
    sqlite-dev \
    tzdata

WORKDIR /app

COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY package.json yarn.lock ./
RUN yarn install

COPY . .

RUN chmod +x ./entrypoints/entrypoint.sh

ENTRYPOINT ["sh", "./entrypoints/entrypoint.sh"]

EXPOSE 3003

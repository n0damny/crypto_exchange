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

RUN bundle exec rails assets:precompile

EXPOSE 3000

CMD ["rails", "server", "-b", "0.0.0.0"]
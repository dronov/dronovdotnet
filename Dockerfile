FROM ruby:3.4.13-slim-trixie AS builder

RUN apt-get update -qq && apt-get install -y --no-install-recommends \
    build-essential \
    nodejs \
    && rm -rf /var/lib/apt/lists/*

RUN gem install bundler:4.0.3 --no-document

WORKDIR /app

COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY . .
RUN bundle exec middleman build

FROM nginx:mainline-alpine3.24

RUN apk upgrade --no-cache

COPY --from=builder /app/build /usr/share/nginx/html

COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]

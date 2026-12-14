# Legacy compatibility container for the original Launchpad project.
# Ruby 2.2.10 / Rails 4.2.10 are end-of-life. Use only for a temporary demo.
FROM ruby:2.2.10

# The original Ruby image is based on Debian Jessie, which is archived.
RUN printf '%s\n' \
      'deb http://archive.debian.org/debian jessie main' \
      'deb http://archive.debian.org/debian-security jessie/updates main' \
      > /etc/apt/sources.list \
    && printf '%s\n' \
      'Acquire::Check-Valid-Until "false";' \
      'Acquire::AllowInsecureRepositories "true";' \
      'Acquire::AllowDowngradeToInsecureRepositories "true";' \
      > /etc/apt/apt.conf.d/99archive \
    && apt-get -o Acquire::Check-Valid-Until=false update \
    && apt-get install -y --allow-unauthenticated --no-install-recommends \
      build-essential libpq-dev libxml2-dev libxslt1-dev nodejs nodejs-legacy ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock ./
RUN bundle install --jobs 2 --retry 3

COPY . .

ENV RAILS_ENV=production \
    RAILS_SERVE_STATIC_FILES=true

# Rails 4.2 needs SECRET_KEY_BASE while compiling production assets.
RUN SECRET_KEY_BASE=launchpad-build-only-key bundle exec rake assets:precompile

EXPOSE 10000

# Render provides PORT at runtime.
CMD ["sh", "-c", "bundle exec rake db:migrate && bundle exec rails server -b 0.0.0.0 -p ${PORT:-10000}"]

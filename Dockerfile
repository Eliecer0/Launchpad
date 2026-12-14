# Temporary compatibility container for the original Launchpad project.
# Ruby 2.2.10 / Rails 4.2.10 are end-of-life; this is not suitable for sensitive production data.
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
      build-essential libpq-dev libssl-dev libxml2-dev libxslt1-dev \
      nodejs nodejs-legacy ca-certificates wget perl \
    && rm -rf /var/lib/apt/lists/*

# Jessie ships libpq 9.x, which cannot authenticate to Render PostgreSQL using SCRAM.
# Build PostgreSQL 10.23 client libraries (SCRAM support starts in PostgreSQL 10).
RUN cd /tmp \
    && wget -q https://ftp.postgresql.org/pub/source/v10.23/postgresql-10.23.tar.gz \
    && echo "39886b7fbf375fdd79e94b676d8346a62c3c190ccf00b3f763002c8fc8fb71f0  postgresql-10.23.tar.gz" | sha256sum -c - \
    && tar -xzf postgresql-10.23.tar.gz \
    && cd postgresql-10.23 \
    && ./configure --prefix=/usr/local/pgsql10 --with-openssl --without-readline --without-zlib \
    && make -C src/bin/pg_config install \
    && make -C src/interfaces/libpq install \
    && mkdir -p /usr/local/pgsql10/include/libpq \
    && cp src/include/postgres_ext.h src/include/pg_config.h src/include/pg_config_ext.h src/include/pg_config_os.h src/include/pg_config_manual.h /usr/local/pgsql10/include/ \
    && cp src/include/libpq/libpq-fs.h /usr/local/pgsql10/include/libpq/ \
    && echo "/usr/local/pgsql10/lib" > /etc/ld.so.conf.d/postgresql10.conf \
    && ldconfig \
    && /usr/local/pgsql10/bin/pg_config --version \
    && cd / \
    && rm -rf /tmp/postgresql-10.23 /tmp/postgresql-10.23.tar.gz

ENV PATH="/usr/local/pgsql10/bin:${PATH}" \
    LD_LIBRARY_PATH="/usr/local/pgsql10/lib" \
    PKG_CONFIG_PATH="/usr/local/pgsql10/lib/pkgconfig"

WORKDIR /app

COPY Gemfile Gemfile.lock ./
# Ensure the pg gem is compiled against the new libpq, not Debian's old copy.
RUN bundle install --jobs 2 --retry 3

COPY . .

ENV RAILS_ENV=production \
    RAILS_SERVE_STATIC_FILES=true

# Rails 4.2 needs SECRET_KEY_BASE while compiling production assets.
RUN SECRET_KEY_BASE=launchpad-build-only-key bundle exec rake assets:precompile

EXPOSE 10000

# Render provides PORT at runtime.
CMD ["sh", "-c", "bundle exec rake db:migrate && bundle exec rails server -b 0.0.0.0 -p ${PORT:-10000}"]

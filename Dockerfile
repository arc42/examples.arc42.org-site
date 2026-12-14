FROM ruby:3.3-slim

LABEL description="examples.arc42.org Jekyll dev image"

# nodejs, npm and chromium run Mermaid at build time (_plugins/mermaid.rb).
# fonts-liberation supplies Liberation Sans, which has Arial's glyph widths,
# so diagram labels laid out here still fit their boxes on a reader's machine.
RUN apt-get update && apt-get install -y --no-install-recommends \
      build-essential git libcurl4 libssl-dev \
      nodejs npm chromium fonts-liberation \
    && rm -rf /var/lib/apt/lists/*

# Puppeteer must use Debian's Chromium, not download its own.
ENV PUPPETEER_SKIP_DOWNLOAD=true \
    PUPPETEER_EXECUTABLE_PATH=/usr/bin/chromium \
    MMDC=/opt/site-deps/node_modules/.bin/mmdc

WORKDIR /tmp/bundle

RUN gem install bundler:2.5.4

COPY Gemfile Gemfile.lock ./

RUN bundle _2.5.4_ config set path /usr/local/bundle \
    && bundle _2.5.4_ install --frozen --jobs 4 --retry 3 \
    && mkdir -p /opt/site-deps

# node_modules lives in the image, not in the mounted /site, so a host-side
# node_modules (built for macOS, say) is never used inside the container.
COPY package.json package-lock.json /opt/site-deps/
RUN cd /opt/site-deps && npm ci --no-audit --no-fund

# One stamp over both lockfiles; jekyll-entrypoint compares it at start-up.
RUN cat Gemfile.lock /opt/site-deps/package-lock.json | sha256sum | awk '{ print $1 }' \
      > /opt/site-deps/.lockfiles.sha256

COPY docker/jekyll-entrypoint.sh /usr/local/bin/jekyll-entrypoint
RUN chmod +x /usr/local/bin/jekyll-entrypoint

WORKDIR /site

EXPOSE 4230

ENTRYPOINT ["jekyll-entrypoint"]
CMD ["bundle", "exec", "jekyll", "serve", "--host", "0.0.0.0", "--port", "4230", "--watch"]

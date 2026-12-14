source 'https://rubygems.org'

# The site is built by our own GitHub Actions workflow (.github/workflows/
# pages.yml), not by the GitHub Pages builder. That is why `github-pages` is
# gone: it forced safe mode, which ignores _plugins/, and it pulled in some
# forty gems and a default theme the site never used. The settings it used to
# inject are written out in _config.yml (see "Formerly injected by
# github-pages" there), so the output did not change when it went.
#
# Jekyll stays on 3.10, the version GitHub Pages ran, until a separate change
# moves it on and diffs the output.
gem "jekyll", "~> 3.10.0"
gem "kramdown", ">= 2.3.0"
gem "kramdown-parser-gfm"
gem "webrick"

gem "json", ">= 2.3.0"
gem "addressable", ">= 2.8.0"

group :jekyll_plugins do
    gem 'jekyll-sitemap'
    gem 'jekyll-seo-tag'
end

group :test do
    gem "html-proofer"
end

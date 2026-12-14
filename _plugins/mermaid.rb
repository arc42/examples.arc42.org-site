# frozen_string_literal: true

# Renders Mermaid diagrams at build time.
#
# A fenced block in any Markdown page or document
#
#     ```mermaid
#     flowchart LR
#       a --> b
#     ```
#     {: alt="Flowchart: a leads to b"}
#
# is replaced, before Liquid and kramdown run, by an image of an SVG under
# /assets/mermaid/, linked to the SVG itself. The reader's browser gets a
# picture and no JavaScript, like every other diagram on the site, and the
# site's image styling applies unchanged.
#
# A diagram stands at the left margin, as its own block; inside a list item
# it is not supported. The alt line is required and must directly follow the
# closing fence, and it is written into the page as escaped text. A
# diagram without one fails the build, as does a diagram Mermaid cannot
# render. Both errors name the file and line. scripts/check-mermaid.sh tests
# the alt rule without a build.
#
# Rendering uses @mermaid-js/mermaid-cli (mmdc), pinned in package.json, and
# a headless Chrome. SVGs are cached by a hash of the diagram source, the
# Mermaid config, package-lock.json and this file, in .jekyll-cache/mermaid/,
# so a build where no diagram changed needs neither Node nor Chrome. The hash
# is also the file name, which keeps the image URLs stable.
#
# Text in an SVG is laid out with the fonts of the machine that renders it.
# _plugins/mermaid-config.json therefore asks for Arial and lets Liberation
# Sans, which has the same glyph widths, stand in on Linux, so that labels
# fit their boxes on the reader's machine as well.
#
# Where mmdc comes from, in this order: $MMDC, node_modules/.bin/mmdc, mmdc on
# PATH. Chrome comes from $PUPPETEER_EXECUTABLE_PATH, else a local Google
# Chrome on macOS.

require "cgi"
require "digest"
require "fileutils"
require "json"
require "open3"
require "tmpdir"

module ArcExamples
  module Mermaid
    # As in CommonMark: a backtick fence's info string has no backtick, so
    # "``` code ``` in a sentence" is not a fence.
    OPEN_FENCE  = /\A( {0,3})(`{3,}|~{3,})\s*mermaid\s*\z/.freeze
    ANY_FENCE   = /\A {0,3}(`{3,}(?=[^`]*\z)|~{3,})/.freeze
    ALT_LINE    = /\A {0,3}\{:\s*alt="([^"]*)"\s*\}\s*\z/.freeze
    RENDER_TIMEOUT = 300 # seconds; a hung Chrome must not hang the build
    URL_DIR     = "assets/mermaid"
    MAC_CHROME  = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

    Diagram = Struct.new(:source, :alt, :file, :line, :key)

    class Error < Jekyll::Errors::FatalException; end

    # An SVG that lives in the cache, published under /assets/mermaid/.
    class SvgFile < Jekyll::StaticFile
      def initialize(site, cache_path)
        @cache_path = cache_path
        super(site, site.source, URL_DIR, File.basename(cache_path))
      end

      def path
        @cache_path
      end
    end

    class Generator < Jekyll::Generator
      safe false
      priority :highest

      def generate(site)
        @site = site
        @cache_dir = site.in_source_dir(".jekyll-cache", "mermaid")
        @salt = salt

        targets = (site.pages + site.collections.values.flat_map(&:docs))
          .select { |item| markdown?(item) && item.content.to_s.include?("mermaid") }

        diagrams = []
        targets.each { |item| item.content = rewrite(item, diagrams) }
        return if diagrams.empty?

        render(diagrams.reject { |d| File.exist?(cached(d)) }.uniq(&:key))
        diagrams.map(&:key).uniq.each do |key|
          site.static_files << SvgFile.new(site, File.join(@cache_dir, "#{key}.svg"))
        end
        Jekyll.logger.info "Mermaid:", "#{diagrams.size} diagram(s) in #{targets.size} file(s)"
      end

      private

      def markdown?(item)
        %w(.md .markdown).include?(File.extname(item.relative_path.to_s).downcase)
      end

      def relative(item)
        item.relative_path.to_s
      end

      # Front matter is stripped from item.content, so a content line number
      # is off by the length of the front matter. Count it back in.
      def line_offset(item)
        file = @site.in_source_dir(relative(item))
        raw = File.exist?(file) ? File.read(file) : ""
        m = raw.match(/\A---\s*\n(?:.*?\n)?(?:---|\.\.\.)\s*\n/m)
        m ? m[0].count("\n") : 0
      end

      def rewrite(item, diagrams)
        lines = item.content.split("\n", -1)
        out = []
        offset = line_offset(item)
        i = 0
        while i < lines.length
          line = lines[i]
          if (m = OPEN_FENCE.match(line))
            indent = m[1]
            fence = m[2]
            close = find_close(lines, i + 1, fence)
            start = offset + i + 1
            raise Error, "#{relative(item)}:#{start}: Mermaid block is never closed" unless close

            alt_match = ALT_LINE.match(lines[close + 1].to_s)
            unless alt_match && !alt_match[1].strip.empty?
              raise Error, "#{relative(item)}:#{start}: Mermaid diagram has no alt text. " \
                           "Put {: alt=\"...\"} on the line right after the closing fence."
            end

            source = lines[(i + 1)...close].join("\n") + "\n"
            d = Diagram.new(source, alt_match[1].strip, relative(item), start, key_for(source))
            diagrams << d
            # Linked to itself: a wide sequence diagram is scaled down to the
            # column, and a click opens it at full size. Written as HTML, not
            # Markdown, so that an alt like "Repository<Order>" or one with
            # Liquid braces in it reaches the page as text. The blank line
            # after it keeps the next paragraph out of the image's <p>.
            url = "#{@site.baseurl}/#{URL_DIR}/#{d.key}.svg"
            out << %(#{indent}<a href="#{url}"><img src="#{url}" alt="#{escape(d.alt)}"></a>)
            out << ""
            i = close + 2
          elsif (m = ANY_FENCE.match(line))
            # Some other fenced block: copy it untouched, so that a Mermaid
            # example shown inside it as code stays code.
            close = find_close(lines, i + 1, m[1]) || (lines.length - 1)
            out.concat(lines[i..close])
            i = close + 1
          else
            out << line
            i += 1
          end
        end
        out.join("\n")
      end

      def find_close(lines, from, fence)
        closing = /\A {0,3}#{Regexp.escape(fence[0])}{#{fence.length},}\s*\z/
        (from...lines.length).find { |j| closing.match?(lines[j]) }
      end

      # HTML-escaped, and Liquid's braces as entities, because Liquid runs on
      # the page after this rewrite.
      def escape(alt)
        CGI.escapeHTML(alt).gsub("{", "&#123;").gsub("}", "&#125;")
      end

      def key_for(source)
        Digest::SHA256.hexdigest("#{@salt}\0#{source}")[0, 20]
      end

      def salt
        config = File.read(config_path)
        lock = @site.in_source_dir("package-lock.json")
        # This file is part of the salt as well: it post-processes every SVG.
        [config, File.exist?(lock) ? Digest::SHA256.file(lock).hexdigest : "",
         Digest::SHA256.file(__FILE__).hexdigest].join("\0")
      end

      def config_path
        File.join(__dir__, "mermaid-config.json")
      end

      def cached(diagram)
        File.join(@cache_dir, "#{diagram.key}.svg")
      end

      # All diagrams go through one mmdc run, so Chrome starts once. If that
      # run fails, each diagram is tried on its own to find the one to blame.
      def render(diagrams)
        return if diagrams.empty?

        FileUtils.mkdir_p(@cache_dir)
        Jekyll.logger.info "Mermaid:", "rendering #{diagrams.size} diagram(s)"
        Dir.mktmpdir("mermaid") do |tmp|
          ok, = run_batch(diagrams, tmp)
          return if ok

          diagrams.each do |d|
            ok, log = run_batch([d], Dir.mktmpdir(nil, tmp))
            raise Error, "#{d.file}:#{d.line}: Mermaid could not render this diagram:\n#{log}" unless ok
          end
        end
      end

      def run_batch(diagrams, dir)
        input = File.join(dir, "in.md")
        File.write(input, diagrams.map { |d| "```mermaid\n#{d.source}```\n" }.join("\n"))
        puppeteer = File.join(dir, "puppeteer.json")
        File.write(puppeteer, JSON.generate(puppeteer_config))

        cmd = [mmdc, "--quiet", "-i", input, "-o", File.join(dir, "out.md"),
               "-e", "svg", "-b", "white", "-c", config_path, "-p", puppeteer]
        log, status = capture_with_timeout(cmd)
        return [false, log] unless status&.success?

        diagrams.each_with_index do |d, n|
          svg = File.join(dir, "out-#{n + 1}.svg")
          return [false, "#{log}\nmmdc produced no #{File.basename(svg)}"] unless File.exist?(svg)

          File.write(cached(d), fix_size(File.read(svg)))
        end
        [true, log]
      end

      # Mermaid writes width="100%" plus a CSS max-width, which suits inline
      # SVG. Loaded as an image, that leaves the SVG without a natural size, so
      # small diagrams would be stretched to the column. Give it the size of
      # its viewBox instead; the site CSS still scales big ones down.
      #
      # Mermaid also counts on the page around an inline SVG for the font of
      # some labels (flowchart labels with htmlLabels off, for one). An image
      # has no such page and falls back to the browser's serif default, so the
      # configured font goes onto the root element for every label to inherit.
      def fix_size(svg)
        svg.sub(/<svg\b[^>]*>/) do |tag|
          box = tag[/viewBox="([^"]+)"/, 1]
          next tag unless box

          w, h = box.split(/[\s,]+/).last(2).map { |v| v.to_f.ceil }
          tag.sub(/\swidth="[^"]*"/, "")
             .sub(/\sheight="[^"]*"/, "")
             .sub(/max-width:\s*[\d.]+px;?\s*/, "")
             .sub("<svg", %(<svg width="#{w}" height="#{h}"))
             .then { |t| with_font(t) }
        end
      end

      def with_font(tag)
        font = JSON.parse(File.read(config_path))["fontFamily"].to_s.tr('"', "'")
        return tag if font.empty?

        if tag.include?(' style="')
          tag.sub(/ style="([^"]*?);?\s*"/) { %( style="#{Regexp.last_match(1)}; font-family: #{font};") }
        else
          tag.sub("<svg", %(<svg style="font-family: #{font};"))
        end
      end

      def capture_with_timeout(cmd)
        Open3.popen2e(*cmd) do |stdin, out, wait|
          stdin.close
          reader = Thread.new { out.read }
          unless wait.join(RENDER_TIMEOUT)
            Process.kill("KILL", wait.pid) rescue nil
            return ["mmdc did not finish within #{RENDER_TIMEOUT} s", nil]
          end
          [reader.value, wait.value]
        end
      end

      def puppeteer_config
        config = { "args" => ["--no-sandbox"] }
        chrome = ENV["PUPPETEER_EXECUTABLE_PATH"]
        chrome = MAC_CHROME if (chrome.nil? || chrome.empty?) && File.exist?(MAC_CHROME)
        config["executablePath"] = chrome if chrome && !chrome.empty?
        config
      end

      def mmdc
        candidates = [ENV["MMDC"], @site.in_source_dir("node_modules", ".bin", "mmdc")]
        found = candidates.compact.find { |c| !c.empty? && File.executable?(c) }
        found ||= ENV["PATH"].to_s.split(File::PATH_SEPARATOR)
                             .map { |p| File.join(p, "mmdc") }.find { |c| File.executable?(c) }
        return found if found

        raise Error, "Mermaid diagrams need rendering, but mmdc was not found. " \
                     "Run `npm ci`, or build with `make site`, which uses the Docker image."
      end
    end
  end
end

# frozen_string_literal: true

# ============================================================================
# Keeps short hyphenated table cells whole, on the hosted examples only.
#
# WHAT IT FIXES. Requirement and decision tables lead with identifiers such as
# G-1, QS-2, R-001 or ADR-12 in a narrow first column. A hyphen is a line
# break opportunity, so the browser set "G-" on one line and "1" on the next,
# and a broken identifier reads as a different one. The 2026-12-14 polish
# kept identifiers in <code> whole; these are plain text and were not covered.
# About 80 cells across six examples, found by the second critique (F11).
#
# HOW. A <td> whose entire content is one token of at most 16 characters,
# with no whitespace or markup and at least one hyphen, gets the class
# `ex-nobreak`, and _sass/_content.scss sets it `white-space: nowrap`. The
# tables already scroll sideways inside .ex-tablewrap, so a whole token can
# widen a table but never the page.
#
# WHY AT BUILD TIME. The same reason as _plugins/empty-table-rows.rb: the
# Markdown under _systems/<slug>/ is other people's documentation and stays
# as imported. Replacing the hyphen with a non-breaking one (U+2011) would
# have changed what a reader copies and what search finds.
# ============================================================================

module TableIdCells
  CELL = %r{<td((?:\s[^>]*)?)>([^\s<]{1,16})</td>}.freeze

  def self.mark(html)
    return html unless html.include?('<td')

    html.gsub(CELL) do
      attrs = Regexp.last_match(1)
      token = Regexp.last_match(2)
      if token.include?('-') && !attrs.include?('class=')
        %(<td#{attrs} class="ex-nobreak">#{token}</td>)
      else
        Regexp.last_match(0)
      end
    end
  end
end

Jekyll::Hooks.register :systems, :post_render do |doc|
  next unless doc.output_ext == '.html'

  doc.output = TableIdCells.mark(doc.output)
end

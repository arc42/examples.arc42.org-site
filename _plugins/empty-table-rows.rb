# frozen_string_literal: true

# ============================================================================
# Drops table rows that have no content, on the hosted examples only.
#
# WHAT IT FIXES. Several imported examples (HtmlSanityCheck, MaMa-CRM) were
# converted from AsciiDoc, and the conversion left a `| | |` line after every
# data row. Kramdown renders each one as a row of blank cells, so a goals
# table showed an empty band between every two goals and looked broken on the
# example most readers open first. Screen readers announced every blank row
# too, doubling the row count they report.
#
# WHY HERE AND NOT IN THE MARKDOWN. The files under _systems/<slug>/ are other
# people's documentation, hosted as they wrote it. This is a presentation
# repair, made at build time, so the source stays exactly as imported and a
# re-import from upstream needs no second clean-up. Decided 2026-12-14.
#
# WHAT COUNTS AS EMPTY. A <tr> whose cells are ALL <td> and ALL hold nothing
# but whitespace or a non-breaking space. Header rows (<th>) are left alone:
# kramdown emits an empty <thead> for a table written without a header, and
# that is a different shape with a different meaning. A row with one filled
# cell is content and stays. A <tbody> left with no rows is removed with it,
# because some sources put a separator line between every row and kramdown
# opens a new <tbody> for each.
#
# SCOPE. Only documents in the `systems` collection. Site pages are written
# here and have no reason to carry an empty row; if one ever does, the fix
# belongs in that page.
# ============================================================================

module EmptyTableRows
  BLANK = '(?:\s|&nbsp;|&#160;| )*'
  EMPTY_ROW = %r{[ \t]*<tr>\s*(?:<td(?:\s[^>]*)?>#{BLANK}</td>\s*)+</tr>[ \t]*\n?}.freeze
  EMPTY_TBODY = %r{[ \t]*<tbody>\s*</tbody>[ \t]*\n?}.freeze

  def self.strip(html)
    return html unless html.include?('<tr>')

    html.gsub(EMPTY_ROW, '').gsub(EMPTY_TBODY, '')
  end
end

Jekyll::Hooks.register :systems, :post_render do |doc|
  next unless doc.output_ext == '.html'

  doc.output = EmptyTableRows.strip(doc.output)
end

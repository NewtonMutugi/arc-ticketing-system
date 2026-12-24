# Ticket designs

Every ticket PDF uses the design selected in **Admin → Settings → Ticket Design**
(`Setting.ticket_design`, default `giraffe`). The setting is global and applies to PDFs
generated after the change, including resent tickets.

| Piece | Where |
| --- | --- |
| Entry point, sample data | `app/services/ticket_pdf_generator.rb` |
| Registry and default | `app/services/ticket_designs.rb` |
| Page size, fonts, text fitting, QR link | `app/services/ticket_designs/base.rb` |
| One class per design | `app/services/ticket_designs/<name>.rb` |
| Artwork and fonts | `lib/assets/ticket/` |
| Sample PDF (admin only) | `GET /admin/ticket_designs/:key` |

All designs are 612 x 180 pt (8.5 x 2.5 in), set once in `Base`.

## Adding a design

1. Put the artwork in `lib/assets/ticket/<name>/`, at a 3.4:1 ratio and without any
   attendee details. 2550 x 750 px prints at 300 dpi.
2. Subclass `TicketDesigns::Base` with `.description` and `#draw(attendee)`. Use `line` for
   text: it shrinks to fit its slot instead of overflowing.
3. Register it in `TicketDesigns.all`. It then appears in Settings with a sample.
4. Scan the sample's QR code with a phone, on screen and printed.

A stored design that is no longer registered falls back to the default.

## Why the samples are PDFs

The settings page embeds the real PDF rather than an image, so the preview cannot drift from
what attendees receive and the app needs no PDF-to-image library.

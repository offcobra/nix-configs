# Data for feature `brave-homepage`: one row of cards per entry.
#   title    heading shown above the cards
#   source   raw Markdown the page fetches on every open (must allow CORS)
#   section  heading inside `source` whose bullet links become cards
#   count    how many links to take from the top of that section
#   page     human page for the same section ("more" link, error fallback)
[
  {
    title = "Stream Aggregators";
    source = "https://raw.githubusercontent.com/fmhy/edit/main/docs/video.md";
    section = "Stream Aggregators";
    count = 5;
    page = "https://fmhy.net/video#stream-aggregators";
  }
]

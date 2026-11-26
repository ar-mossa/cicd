# Turns report/index.Rmd into a web page: _site/index.html
# Use it locally:   Rscript render_report.R
# In GitHub Actions this page is then published to GitHub Pages.

rmarkdown::render(
  "report/index.Rmd",
  output_dir = "_site",
  knit_root_dir = getwd()
)

# ecn372-hw1: creating plots using ggplot2
# ======================================================================
#
# -----------------------------------------------------------
# 0) Setup
# -----------------------------------------------------------

# Run from project root (directory containing scripts/, src/, data/).
# If we're in scripts/, step up so that src/packages.R and data/ are found.
if (!file.exists("src/packages.R") && file.exists("script.R")) setwd("..")
stopifnot(file.exists("src/packages.R"))

source("src/packages.R")
ensure_default_cran_mirror()
load_lecture_packages()

fig_dir <- "output/figures"
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

# -----------------------------------------------------------
# 1) Data: create log scale GDP per person
# -----------------------------------------------------------

# Gapminder: add log-scale GDP per person (gdpPercap is GDP per capita).
gapminder <- gapminder::gapminder %>%
  mutate(log_gdpPercap = log(gdpPercap))

# -----------------------------------------------------------
# 2) Creating plots: generate plots using ggplot2
# -----------------------------------------------------------

# Scatterplot: log GDP per person vs life expectancy (with trend), year 2007 only.
# Points colored by continent, size by population; linear trend per continent + overall (black).
continent_colors <- c(
  Africa = "#ea6969",
  Americas = "#bebe47",
  Asia = "#67f097",
  Europe = "#4dace8",
  Oceania = "#be68f4"
)
gm_2007 <- gapminder %>% filter(year == 2007)
# X-axis: show GDP in dollars at these levels (data are natural log of gdpPercap).
x_breaks <- log(c(500, 1000, 2000, 5000, 10000, 20000, 50000))
x_labels <- c("$500", "$1,000", "$2,000", "$5,000", "$10,000", "$20,000", "$50,000")

p_gdp_life <- ggplot(gm_2007, aes(x = log_gdpPercap, y = lifeExp, color = continent)) +
  geom_point(aes(size = pop), alpha = 0.5) +
  geom_smooth(method = "lm", se = FALSE, linewidth = 0.35) +
  geom_smooth(
    inherit.aes = FALSE, aes(x = log_gdpPercap, y = lifeExp),
    method = "lm", se = FALSE, color = "black", linewidth = 0.35
  ) +
  scale_color_manual(values = continent_colors) +
  scale_size_continuous(
    range = c(0.5, 6),
    name = "Population",
    breaks = c(1e6, 1e7, 1e8, 1e9),
    labels = c("1,000,000", "10,000,000", "100,000,000", "1,000,000,000")
  ) +
  scale_x_continuous(breaks = x_breaks, labels = x_labels) +
  labs(
    x = "GDP per person (log scale)",
    y = "Life expectancy (years)",
    title = "Health and wealth across countries (2007)",
    subtitle = "Point area proportional to population; lines are fitted trends (overall + within continent)",
    caption = "Data: gapminder package"
  ) +
  theme_minimal() +
  theme(
    legend.title = element_text(size = 4),
    legend.text = element_text(size = 3),
    legend.position = "top",
    legend.direction = "horizontal",
    legend.box = "horizontal",
    axis.title = element_text(size = 6),
    axis.text = element_text(size = 5),
    plot.title = element_text(size = 7),
    plot.subtitle = element_text(size = 5),
    plot.caption = element_text(size = 4, hjust = 1)
  )

ggsave(file.path(fig_dir, "figure-1-bubble-trends.pdf"), p_gdp_life, width = 6, height = 4)

# Heatmap: life expectancy over time, top 5 countries per continent by 2007 population.
heatmap_years <- c(1952, 1957, 1962, 1967, 1972, 1977, 1982, 1987, 1992, 1997, 2002, 2007)
top5_by_continent <- gm_2007 %>%
  group_by(continent) %>%
  slice_max(pop, n = 5) %>%
  ungroup() %>%
  select(continent, country, pop)
gm_heat <- gapminder %>%
  filter(
    year %in% heatmap_years,
    country %in% top5_by_continent$country
  ) %>%
  left_join(select(top5_by_continent, country, pop_2007 = pop), by = "country")

p_life_heat <- ggplot(gm_heat, aes(x = factor(year), y = reorder(country, -pop_2007), fill = lifeExp)) +
  geom_tile() +
  scale_fill_viridis_c(option = "plasma", name = "Life exp.") +
  facet_wrap(vars(continent), scales = "free_y", ncol = 1, strip.position = "left") +
  labs(
    x = NULL,
    y = NULL,
    title = "Life expectancy heatmap (largest countries by population)",
    subtitle = "Life expectancy heatmap (largest countries by population)",
    caption = "Data: gapminder package"
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1, size = 6),
    axis.text.y = element_text(size = 6),
    axis.title = element_text(size = 6),
    strip.text = element_text(size = 6),
    strip.placement = "outside",
    legend.title = element_text(size = 6),
    legend.text = element_text(size = 5),
    plot.title = element_text(size = 8),
    plot.subtitle = element_text(size = 6),
    plot.caption = element_text(size = 5, hjust = 1)
  )
ggsave(file.path(fig_dir, "figure-4-heatmap.pdf"), p_life_heat, width = 8, height = 6)

# Unit tests for the shared tractoverse brand

# tractoverse_packages() lists the six family members
pkgs <- tractoverse_packages()

expect_length(pkgs, 6)
expect_identical(
  names(pkgs),
  c("fiber", "master", "rtists", "riot", "toad", "bot")
)
expect_true(all(nzchar(pkgs)))

# tractoverse_brand() returns the single source of truth
brand <- tractoverse_brand()

expect_true(is.list(brand))
expect_identical(sort(names(brand)), c("packages", "palette", "shell"))

expect_length(brand$palette, 6)
expect_identical(
  names(brand$palette),
  c("fiber", "master", "rtists", "riot", "toad", "bot")
)
expect_true(all(grepl("^#[0-9a-fA-F]{6}$", brand$palette)))

expect_length(brand$shell, 5)
expect_true(all(grepl("^#[0-9a-fA-F]{6}$", brand$shell)))

expect_identical(brand$packages, pkgs)

# tractoverse_theme() locates the shared stylesheet
theme <- tractoverse_theme()

expect_true(file.exists(theme))
expect_match(theme, "tractoverse\\.scss$")

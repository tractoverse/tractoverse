# Unit tests for the tractoverse meta hex logo

# tractoverse_logo() returns the logo as an RGBA pixel array
logo <- tractoverse_logo()

expect_true(is.array(logo))
expect_true(all(dim(logo) == c(1024, 1024, 4)))
expect_true(all(logo >= 0 & logo <= 1))

# A hex logo is drawn on an opaque dark canvas: the corners carry the shell
# background while the centre is opaque signature ink.
expect_true(logo[1, 1, 4] == 1)
expect_true(logo[512, 512, 4] == 1)
expect_true(logo[1, 1, 1] < 0.2)   # dark shell background, not the bright strands
expect_false(all(logo[56:970, 113:911, 1:3] == logo[1, 1, 1:3]))

# tractoverse_logo_file() returns the path of the shipped logo
src <- tractoverse_logo_file()

expect_true(file.exists(src))
expect_match(src, "tractoverse\\.png$")
expect_true(file.info(src)$size > 10000)

# The file and the array are the same image
expect_identical(unname(tools::md5sum(src)), unname(tools::md5sum(
  system.file("brand", "logos", "tractoverse.png", package = "tractoverse")
)))

# tractoverse_logo_file() copies to a user path
dest <- tempfile(fileext = ".png")

result <- tractoverse_logo_file(dest)

expect_true(file.exists(dest))
expect_identical(result, dest)
expect_identical(unname(tools::md5sum(dest)), unname(tools::md5sum(src)))

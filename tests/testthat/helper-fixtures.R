fixture_traits <- function() {
  utils::read.delim(test_path("fixtures", "synthetic_traits.tsv"), colClasses = "character")
}

fixture_import <- function() {
  read_associations(test_path("fixtures", "synthetic_associations.tsv"), fixture_traits())
}

# Reconstruct the original V33 package from the five V32 ZIPs and V33 delta parts.
# Download every required archive and this script/map into one local directory.
local({
  script <- tryCatch(sys.frame(1)$ofile, error = function(e) NULL)
  if (is.null(script)) {
    a <- grep('^--file=', commandArgs(FALSE), value = TRUE)
    if (length(a)) script <- sub('^--file=', '', a[1])
  }
  if (is.null(script)) for (fr in rev(sys.frames())) {
    if (exists('ofile', fr, inherits = FALSE)) {
      candidate <- get('ofile', fr, inherits = FALSE)
      if (is.character(candidate) && length(candidate) == 1L && file.exists(candidate)) {
        script <- candidate; break
      }
    }
  }
  input <- if (is.null(script)) getwd() else dirname(normalizePath(script, winslash = '/'))
  map <- read.csv(file.path(input, 'V33_file_map.csv'), stringsAsFactors = FALSE)
  safe <- function(x) !any(grepl('(^/|^[A-Za-z]:|(^|/)\\.\\.(/|$)|\\\\|[\r\n])', x))
  stopifnot(!anyDuplicated(map$path), safe(map$path), safe(map$source_path), safe(map$archive),
            all(basename(map$archive) == map$archive))
  archives <- unique(map$archive)
  absent <- archives[!file.exists(file.path(input, archives))]
  if (length(absent)) stop('Missing ZIP files: ', paste(absent, collapse = ', '))
  home <- Sys.getenv('USERPROFILE', unset = path.expand('~'))
  dest <- file.path(home, 'AMBFA_V33_Rebuilt')
  if (dir.exists(dest)) stop('Choose a fresh output by renaming ', dest)
  dir.create(dest)
  for (name in archives) {
    rows <- map[map$archive == name, , drop = FALSE]
    tmp <- tempfile('v33_rebuild_', tmpdir = home); dir.create(tmp)
    zip <- file.path(input, name)
    listed <- unzip(zip, list = TRUE)$Name
    stopifnot(safe(listed), all(rows$source_path %in% sub('^\\./','',listed)))
    unzip(zip, exdir = tmp)
    from <- file.path(tmp, rows$source_path)
    stopifnot(identical(unname(tools::md5sum(from)), rows$md5))
    for (i in seq_len(nrow(rows))) {
      out <- file.path(dest, rows$path[i])
      dir.create(dirname(out), recursive = TRUE, showWarnings = FALSE)
      stopifnot(file.copy(from[i], out, overwrite = FALSE))
    }
    unlink(tmp, recursive = TRUE)
    cat('Verified:', name, '\n')
  }
  stopifnot(identical(unname(tools::md5sum(file.path(dest, map$path))), map$md5),
            setequal(list.files(dest, recursive = TRUE, all.files = TRUE, no.. = TRUE), map$path))
  cat('REBUILD VERIFIED:', nrow(map), 'files.\n')
  cat('Package root:', normalizePath(dest, winslash = '/'), '\n')
  cat('From that directory run: Rscript VERIFY_V33.R verified_v33\n')
})

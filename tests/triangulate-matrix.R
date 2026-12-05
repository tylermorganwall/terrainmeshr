library(terrainmeshr)

# A planar height field needs just two triangles regardless of grid size.
heightmap <- matrix(as.double(seq_len(20)), nrow = 4L)
mesh <- triangulate_matrix(heightmap, maxError = 0)
stopifnot(
  identical(dim(mesh), c(6L, 4L)),
  identical(colnames(mesh), c("x", "y", "z", "id")),
  all(is.finite(mesh)),
  identical(as.integer(mesh[, "id"]), rep(1:2, each = 3L)),
  all(mesh[, "y"] == heightmap[cbind(mesh[, "x"], ncol(heightmap) - mesh[, "z"] + 1)])
)

# Offsets move the grid coordinates, not its elevations or triangle IDs.
shifted <- triangulate_matrix(heightmap, maxError = 0, start_index = 0)
stopifnot(
  all(shifted[, "x"] == mesh[, "x"] - 1),
  all(shifted[, "z"] == mesh[, "z"] - 1),
  identical(shifted[, c("y", "id")], mesh[, c("y", "id")])
)

# Check the alternate up-axis against the same mesh, independent of winding.
z_up <- triangulate_matrix(heightmap, maxError = 0, y_up = FALSE)
xyz <- function(x, columns) sort(apply(x[, columns], 1L, paste, collapse = ","))
stopifnot(identical(xyz(z_up, c("x", "y", "z")), xyz(mesh, c("x", "z", "y"))))

# A nonplanar field exercises refinement and the triangle limit.
hill <- matrix(0, nrow = 5L, ncol = 5L)
hill[3L, 3L] <- 5
fine <- triangulate_matrix(hill, maxError = 0)
limited <- withCallingHandlers(
  triangulate_matrix(hill, maxError = 0, maxTriangles = 2, verbose = TRUE),
  message = function(m) {
    stopifnot(grepl("Number of triangles reduced", conditionMessage(m), fixed = TRUE))
    invokeRestart("muffleMessage")
  }
)
stopifnot(nrow(fine) > nrow(limited), nrow(limited) == 6L, all(is.finite(fine)))

# =============================================================================
# SYNOLOGY DSM — FOLDER
# =============================================================================
# A folder inside a shared folder (File Station). Changing the path renames or
# moves the folder with its contents, also into another shared folder. A
# destroy deletes only an empty folder, and only once deletion_protection is
# off; force_destroy deletes it with everything in it.
# =============================================================================

resource "synology_filestation_folder" "this" {
  path                = var.path
  create_parents      = var.create_parents
  deletion_protection = var.deletion_protection
  force_destroy       = var.force_destroy
}

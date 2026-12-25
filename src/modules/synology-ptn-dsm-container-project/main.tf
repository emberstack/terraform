# =============================================================================
# Container Manager project from a compose file the module writes
# =============================================================================
# The compose file is a synology_filestation_file and the project points at it
# with compose_file, rather than passing content to the project: the project
# would then always write compose.yaml, and this keeps the file name the caller
# chooses. A project on compose_file only rebuilds on the next apply after the
# file changes, so the file's MD5 goes into rebuild_triggers to rebuild in the
# same apply.
#
# Secret files (an env_file, for example) are written write-only, so their
# content stays out of plan and state, and DSM's copy is never read back: a
# new version rewrites the file. Their versions go into rebuild_triggers too,
# which also orders them before the build.
#
# Deletion protection defaults to off: the provider offers it for the folder
# only, not the project or the compose file. force_destroy stays off, so a
# destroy keeps a folder that still holds files the module did not write, such
# as bind-mounted data.
# =============================================================================

resource "synology_filestation_folder" "this" {
  path                = var.path
  deletion_protection = var.deletion_protection
}

resource "synology_filestation_file" "compose" {
  path    = "${synology_filestation_folder.this.path}/${var.compose_file_name}"
  content = var.compose_content
}

resource "synology_filestation_file" "secret" {
  for_each = var.secret_files

  path               = "${synology_filestation_folder.this.path}/${each.key}"
  content_wo         = var.secret_file_contents[each.key]
  content_wo_version = each.value
}

resource "synology_container_project" "this" {
  name         = var.name
  path         = synology_filestation_folder.this.path
  compose_file = synology_filestation_file.compose.path
  running      = var.running

  rebuild_triggers = merge(
    var.rebuild_triggers,
    { for name, file in synology_filestation_file.secret : "secret:${name}" => tostring(file.content_wo_version) },
    { compose_md5 = synology_filestation_file.compose.md5 },
  )
}

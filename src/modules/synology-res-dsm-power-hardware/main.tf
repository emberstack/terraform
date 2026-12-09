resource "synology_power_hardware" "this" {
  fan_speed_mode = var.fan_speed_mode
  led_brightness = var.led_brightness
}

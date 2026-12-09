output "id" {
  description = "Resource ID of the hardware settings. DSM keeps one, so this is always `hardware`."
  value       = synology_power_hardware.this.id
}

output "fan_speed_mode" {
  description = "The fan speed mode as read back from DSM; null on a DSM without fan control."
  value       = synology_power_hardware.this.fan_speed_mode
}

output "led_brightness" {
  description = "The LED brightness as read back from DSM; null on a DSM without adjustable LED brightness."
  value       = synology_power_hardware.this.led_brightness
}

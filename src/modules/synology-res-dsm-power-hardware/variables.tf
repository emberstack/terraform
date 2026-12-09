variable "fan_speed_mode" {
  description = "The fan speed mode, as DSM names it: `fullfan` (Full-speed mode), `coolfan` (Cool mode), `quietfan` (Quiet mode), `quietstopfan` (Low-power mode), or `highfan` and `lowfan` on models without Cool mode. A model offers only some of them, and the apply refuses one it does not offer. Null leaves it unmanaged."
  type        = string
  default     = null

  validation {
    condition     = var.fan_speed_mode == null ? true : contains(["fullfan", "coolfan", "quietfan", "quietstopfan", "highfan", "lowfan"], var.fan_speed_mode)
    error_message = "fan_speed_mode must be fullfan, coolfan, quietfan, quietstopfan, highfan or lowfan, or null."
  }
}

variable "led_brightness" {
  description = "The LED brightness, as DSM's slider sets it: 0 turns the LEDs off, and the top of the model's range, 3 or 7, is DSM's default. The apply refuses a level above the model's range. The brightness schedule is not managed. Null leaves it unmanaged."
  type        = number
  default     = null

  validation {
    condition     = var.led_brightness == null ? true : var.led_brightness >= 0 && var.led_brightness <= 7 && floor(var.led_brightness) == var.led_brightness
    error_message = "led_brightness must be a whole number from 0 to 7, or null."
  }
}

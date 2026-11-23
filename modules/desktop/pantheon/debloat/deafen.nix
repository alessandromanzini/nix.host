# deafen.nix

{ lib, ... }:
{
  # 1. Override Pantheon's default audio server.
  services.pipewire.enable = lib.mkForce false;
  services.pulseaudio.enable = false;
  security.rtkit.enable = false;

  # 2. Block sound hardware at the kernel level.
  boot.blacklistedKernelModules = [
    "snd"
    "snd_pcm"
    "snd_hda_intel"
    "snd_usb_audio"
    "pcspkr" # Also disables the motherboard beep.
  ];

  # 3. Prevent services trying to spawn PulseAudio.
  environment.etc."pulse/client.conf".text = lib.mkForce ''autospawn = no'';
}
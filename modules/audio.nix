# modules/audio.nix

# Sound. Off by default: a machine without it gets no sound server and no
# sound drivers at all.

{ config, lib, ... }:
{
  options.host.audio.enable = lib.mkEnableOption "sound (PipeWire)";

  config = lib.mkMerge [
    (lib.mkIf config.host.audio.enable {
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        pulse.enable = true;
      };
      security.rtkit.enable = true; # Realtime scheduling for glitch-free audio.
    })

    (lib.mkIf (!config.host.audio.enable) {
      # 1. No sound server.
      services.pipewire.enable = false;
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

      # 3. Stop apps trying to spawn PulseAudio themselves.
      environment.etc."pulse/client.conf".text = "autospawn = no";
    })
  ];
}
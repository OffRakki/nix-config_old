{ pkgs, ... }:

{
  # User info
  users.users.rakki = {
    isNormalUser = true;
    extraGroups = [ "audio" "wheel" ];
    shell = pkgs.fish;
    # Grab hashed password from /data
    passwordFile = "/data/home/rakki/.password";
  };

  # Allow swaylock
  security.pam.services.swaylock = { };

}

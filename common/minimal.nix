# Base configuration for all NixOS hosts
{ pkgs, inputs, outputs, config, home-manager, lib, stdenv, fetchFromGitHub, rustPlatform, ... }: {
  
  imports = [
      inputs.sops-nix.nixosModules.sops
    ] ++ (builtins.attrValues inputs.merpkgs.nixosModules) ++
    (builtins.attrValues inputs.merpkgs.homeModules)
  ;

  nixpkgs.config.allowUnfree = true; # Allow unfree packages

  # Common Packages
  environment.systemPackages = [
    pkgs.curl
    pkgs.htop
    pkgs.sops
    pkgs.killall
    pkgs.age
  ];

  # Enable sysrq keys that for some dumb reason come disabled by default
  boot.kernel.sysctl."kernel.sysrq" = 1;

  # Garbage Collector
  nix.settings.auto-optimise-store = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "-d --delete-older-than 30d";
  };

  # Flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.extraOptions = "experimental-features = nix-command flakes";

  # Trusted users
  nix.settings.trusted-users = [
    "root"
    "luana"
    "@wheel"
  ];

  # Sudo
  security.sudo = {
    enable = true;
    extraRules = [{
      commands = [
        {
          command = "${pkgs.systemd}/bin/reboot";
          options = [ "NOPASSWD" ];
        }
        {
          command = "${pkgs.systemd}/bin/poweroff";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/poweroff";
          options = [ "NOPASSWD" ];
        }
      ];
      groups = [ "wheel" ];
    }];
    extraConfig = with pkgs; ''
      Defaults insults
      Defaults pwfeedback
    '';
  };

  # Sops
  sops.defaultSopsFile = ../secrets.yaml;
  sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

  # Trust SSL cert for NAS
  security.pki.certificateFiles = [
    ../Yoke/rootCA.pem
    ../Yoke/yoke+11.pem
  ];

  # Git
  programs.git.enable = true;
  programs.git.lfs.enable = true;

  # Tailscale
  services.tailscale.enable = true;

  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = true;
    settings = { 
      PermitRootLogin = "prohibit-password";
      X11Forwarding = true;
      Macs = [
        # Default
        "hmac-sha2-512-etm@openssh.com"
        "hmac-sha2-256-etm@openssh.com"
        "umac-128-etm@openssh.com"
        # Non OpenSSH compatib
        "hmac-sha2-256"
      ];
    };
  };
  programs.ssh.forwardX11 = true;
  programs.ssh.setXAuthLocation = true;
  users.users."root".openssh.authorizedKeys.keys = [
  "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVALQYOz64aXsc3VXpYpRrhaJkwtlv6pYxE174gwXay2cqgfVWmYmCV4asiIWxrkA6QxSKkSOj8SgAhySYj8XyDfSZgFCwNy90HKmVSbNjgec78DN1jwCSjV37YOQIkwENyeqLcsC823QjF/C7UKxHZNs6NStzRm6tmMYt/CyBfE+oXp51lLX73iwjo938KPXejAsR8K9+4020nKe9Ods3Qorp+Pc/HMQYSn+HHvKOZAdGymqMIngQzzbHUQZHILJ1X+WDVOLmoUwPzjcB6K+omARmUrFjp+jKkmTL39E0ifPtIdkJ0jHdqEaYrkmwOaEP38g6TI8yaQudDd6nNR+UqgyMFZM7F8s7J6wJ8wytmyA1v0SAhBUtgV/Hml9MgMlYlZpRTGQRGRGB558CVHRaR3WKbU91TeBzLYQQq410NJNf5GYrmmMtF9ZdSxkv1hBJVLjjxVAxL0cklk09rMR4j3x/bGIBSm2Mc6+FANYDSFfjcMPiytlaqf7LxnJxm99MlrUGFvLRrkPPOHUaChVWeZmnWKv7wIHZk5knMw330bn2I4mlCdtO6UKz9eNyz5LEMGSTsiNn5JQcrvoTGU4xJ3iijpPb1vhqUVP/OOVlw0lLNaJw0FdbYN3gaBr4k+ZTehjWo1QmUrqhAOt/C7mGIhrtBbnafCd+fS2auPwmPI+zQho8LR+c8Z2AqXultVXfcsFqee7j6cvVSF8WsgfS9NDmYuFRENSxyW0LlxrveWJoFfM07aVup9OPpLB7594UeO+virQIpKClLxl/F1qyBHibE/m5YW7tLeHcRfZWAlj0krXrrspqfSZIe3fL6kVjiHLof89SXpNOL3yDWNxZFmmHl7HB+Wc6L9TtPhrvTCWlrp+iKpYV/YBH/xr1Yi1s1R1YZr9XOe+/wdhOdYl/EXp6oEv/VmkYzwIrCqjDEcKWDRO3UAGnGm2JTP6aaC6rWVKFLgpj9F+trVsEmTRxxo9+pO8j0uqjgsZHM7j10gsUIuQa+yi3aNs2ehSgsD1dPRQEIA9DZz8HS4UhcZXQOYhAv59uemMRdbJXc8ciY6JYKn2vzIbsR4gJa7yl8uPjuZKPD+ai3Z8GXJ45QdXnisN5WrN008dqfxs1hGKKpa3F/+KZVQ4n/g4o0NVRJXpDsNqx1AEVl+Bv1j/jncZl6fssJfJm8lzc6rJvqpYiN7mpvYQ7qIrcevcv1qrEWRmoSPRIhfkQNULUdXNuHfrU3qjNT94jMNqETbXKGdoGJzPGv/xnhXc78S9vrWwyDaTN2zA6vKMyvW4q+7rzZAq87qFQrihkHvpFiN5dR5ioq47WZYryNTTgdo8rHTthduC3aUlIrjrIWhw66HsqgpHmF3E3nh64tjPD5j6NmRAkF4U/4AVWFa2tjqY9jtgWDK95lmIoWA4kYtcakkgHiTN4im1XXC5pmwXPnnxDkiFVxMGYIaU6/D+oNBUqh7s88jw7g0MXlQ+0tpHQKuGdSGYD5LzwOVz/V2luT6QgWcwMJga4WTbLjPIu4yp5P1jRQ2x7KK74/0+la9jY4JHEphk6up2K+qEopA2H/UnkCbEtHbOG7dUgUMlghPJhIMb1IIfvjXNUFlcnNahErkaIW2JdJZskZm+i3iMQ45h6bhDfoi8AyfP/UNeZDxWfcqSlmfg57wyElf1AtSfK37OXwz3b4r3RA9zDwLXdfqrYN4AtGJeoGx/4EeC6cpbacw7j4gfhCvjv/nMEMD4yU+gucl3gDOYzkSId2ssqNTfByNmOnc+sav6Uu2+tzQGr8872BQU2g luana@Luana-X670E"
  "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAhrn+uLBz7TBz12LrNNWOZPX4w0vLSCFsETlQTmw83UuC8faRkHcyuwCf3slYhdGL7roVVChAMDTOi48Fs/oOrdxr6z4KbrQ3A3Kp8n04x7Bg1rDt8xx7GYDza8yzFsMGaDI8b6Ob/w3jIp9f8Ey/8BtEDxMGP4lY7rhvAzLbk08fxP3SbIFPlarwbE/nDRTgqowXTaKvCuu5Ge/4X7WT1/L+LSLnf80dVoikIL/j3Br6bCQ7oNO2Ejd3L6KBmJ4ROFWwhBS6aS/YC8JtMqZyzx9SiZU3nRXPSBWEiITHxy3tAgGT1iMyR43ZaYAMA8MgNqY42GIyr2IctO+kNprtE5ORw6b2gm0+FjNCSXWa9U96gNOUB5rI1aqY2rbxPJdNSF4miRM8DAE4DO5EpPGcbz8sXQRIVWf942rb7WqgmKU2MiHPG0/PdwwE271rP+5npVXGgdslTwrOaJRDfRR+A1C8YIo0m91MnNN/Xa+8pAxWB6K3D6uvZJuzigW4c5AE5sxzHyI53KFeY06TroHSEtoftDeaxQ79ewV7ZqQpGVgeyHavFKn4F6OEumBaT+Nx91O6QP6hCMt/1RT7vyLXMhllVG1euKlnh+CwO/WfGT0mIsu+p+g4yWDG0n9JtNzYFwfLsoqjBdgoYpOIrIKgApPkG2xE5T+Mty682HaA6lQadhM1B6oaO/FQdDUG7RDWrw2swGOr5Xx+jZmWD+p69FwIxiqKRVwGQXZnZbBJtTxbXod62txS3CuG82irCbqNSqWPQyxAXGxxILpOeEqiu6cFgTx6HIRU9XNQ1tvXHSU3hPHOEsu03rN8b3lcaiDww3BSSIJh9UWnVSIKpXtkyDivqyWdq4ZIuj3s6jryxjCHsm9gg5ATKn2npmPF4dO2fiQW9t2m7uIRXz2ZxebxwsJjk+ZadFfSsMlWq3/1d2/+WE9bMgpNX6077+KbaB2VdJRhJB4MyR9jP9ZDJRhMxvuG06dFC+bNogYQWjZJdkPWDoS3yB9gBc0hY4j3d2HZqYzzuPPOrakm8M/NkuRzH+yffQKNNeMDXxpv+oKsgIHPlL+Dg/XvGNtYR/xgrDQGNI3S70XgeHg92ve0x6mwaUpaTYLMFdHCvvkPHiYNcUHtTyr+C/c5sh0hoAvUzVDRplAAUIO0rfPx44FZ+PnPZpwnvdaKBBUSlvA0NNbbo2XD2CeUelJPzwblNstzfqbcie5OlruKYbLuBKvAv0KpUK4jIheLYrIPSUTKIExCL30cgT4y+dC2qdnYtexzcq6wFMcY6eB3NyYxv0pcSP4CP7lbYPU9eHKQaxnY3/p699MpJgiefSV4s8TF3ojGLJOOCCZvBTBbhMRgAi8L8eGphn+864KZKXgLUatJcf9OdoMTHHWBCx9LHqIIbT92lpUBT6a+TLBqhyiGko8OYB6+bbpC081x8teVTvzolSxezKQJlHJShmUIixUaVWkDKs5HR3xGqgUiPQgFygZiFxb26RkINNna+c/PZSZBE0wczFaNji7z05uzU1PFMqvC+2YVveiD0JlsryJ8Xc1NAVPvEoxENvdHRBNF8OeaaAxrFp/Znao0vl+/vvz2MDRg7SutlKwvEaPXi4iYULN+gT0bHwv4IM95wDotoLAJK/Lr8m+PIwRr5H6BBDUTAO7qZGOGzqq0qYT0125MUhlbeSlmi89fd0iq8MyOrFOBLXU/zLw+amnJZzkl1v+xD0lK3BsxQfQkwsek0m4/KJtHT2mFDzmlsUncXFwRix+c2Nq8eVSkVw9uZSEv3R7IwWn/DRPS luana@Sanni"
  "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVA4LC/XucGKe+LKJAUcJ1/K58tnIBSk4/RFlBR2nuCgE1e2aUbgVAeYg6WUq4qC23CCXStRB/Eb/mlhGpyVwkXqXAYHGRKV1VnrsiIGb2kPME1RaDCXYKDBQFaRwbihVQ10uL0dYrlrncpT7pQk3JDOx0VQCTjd+W7kWxa/tKP7h6eNNYx1Qw3Y32ONLeyYRLgr0YaySBMVmUp4AS8M5apSDrs6tQ39q5+sWMVkoVnO0/x3R/V23uiY+eg1N6Gpy3d8IhABwEh+verFGZM722OZjAOO20ljRCuj52q5d3OtDkGEpfA28TxY9tgywp5GIPyu9vM2ZVZcxa2bInoJTH0BMHYrMf6jUWHbI22A2rHBSpNv4sw3ULoD4Cp1lSc7WRYRFEU+oT0MDHmq5CrV2uBV8Zsn3bStzwgFdktlEuNuTWqCMNRmmNT668IbzEAUrcHML1DRLzsgUpR+SVT6TJW5QX2S6oUTZpUy31SRtD70l82PKVhniiXGpVhgfXbXDfo+6JF2rhuyWFkhtfrrlBw0GqPGGy7R+abnUBgOwvfQmBss2Zw2TywMLGLTfFL9whkjAOfUZziCwfaxKXAQZnp3I/fEfZeFtg7GvEsTRan+QABDIo+OZfoDxg7T43YNM4nOW496pYa3ybWtSlHxQULO6AGgyb9tSTqjPPZq1f4B9jKqMbsQ0GJg4Em90xy9ac4Gt6OJMcRB+BXfjRROv2aImQl7lc8kqMOPcyjq8HB43BY3UFsyFZ7wuP6oNdYHLfKTgBy+eMEF8iy42GuImXy+Al5JaL1DaHtQiJfeG72s2lGjwzs6z21SHtqPXqq3yD+D+4xn9hC201fYJoJaJ1BOPEnNWQWwZfA8KXE8EX7mhTQcNqRmKU0IsTDBjt7f+5Ojb947mDBbcBy2Ivi7Z9icmdtbEHuaJYTTIAzXPICluF/SbsX2y+wqjW3cXBVJCH7dlYXAkia5A0YvrdX2DYLlApcRntQAXqMLd9w6M7BJIvVaeneW3xbFT5cVxaLYHO8AgYe8xJlpzZ9rliLIa/tt3hc0iFbzCWkD0C9PEcGyUC5qxbHX1Q4/f4jKjnvYDnem3JXR0CCGf2jSFaYdAkwAtIDLJHzGoBVG5Gcs91+1/gTR1yvqkMnSbUcL/atE+I/Yi5NmzKP0BuX2vkVuo2Xwf1oUg9/lcvQm8ywFWp8fEq01PGRm5menkhavqbCLdUiToYWkwPTNczDFN0YqyM5ObXdNCjqbFJvGyU05K+b0jhyAxYvcr6wL2l+k0fxxSm8fNhb3Vd618iFQfSiQZWjodmZqAlS9mwFe3xr4nMI65R2EuHNh6BI/cLjUhFA7TVoDerfS0Gt0aQo4WyCsfJ2Yq9JZge8XaQbfoFofyYBeg2ofCzNB1ohoPQAH7XQMXHr1aWeNCNtPVR28gn3iHCzMh/R73APIShAUmupSpuP0lOX/xCcTASfJEatMKh1uQazDG2EvOebn8IbSNT1cz+uHwzqsbYJR4O8uNfbA4wEteOC+9OSvFs/9erYxfZKFoJRPBsM3sj36gDT8unKvexJWYl3bDxX6He4Fo4ZZYYs/AfEqwzeS/n3DJPI1lLB0fGMa7qApGG+g04rUBILE7N0z8+42e65vUWkmbb7/R7QI5jRCHPrepvg23kcUon15dC7DcVHC0M0fwkbFB8aEc/aN6iOuzvPdmA4D7iHnnvZzJ4topTTsvFs092YASd9An4jnWFQfPLlwT/ioAh5OWIGLfuQVR/oRbbehjxLLC5c16IMkof0SOLlXWR79OIyrIT4 u0_a147@localhost" # termux
  "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAJ/y3xRyXudYZuJh3QQt7bKKLSrEv9S0D7Hxakx+9BZQDt2P+ei+SFVGKbKr/FhNe0Gh+ebaNFAJT6ie1Zdva1hIo24yOuuXBlzH1oquAPpsFKvj8SyNvSsY+PqGrlJwUKRH0GiVMSNQu4fJxintjB/x5M6cJ4MQrUX0ghG1ZTGF2XbqPKR/aowvkOXB1no6zw4zF3Dp4A+9KZQcfT2UhNP20pGmOgBULWItKCa79DCX0pGT5emxSssmQFihPtLOE9x8MH6UsZcKFEAXjxGMhGFThtvJn0YX10JWn4HmXlH9kkjwFxje61VNWGQMHV0qJanu/wufjLqT7hskRBQBbko0NMDMA/Wwz0pTrFA9ochtW5mx5eBSZkUBg4qqIwYhqWOGm9BjdwbFjjXq0kt1NJLxL6yY/d6DKGo9O/DSoki35scApTu4G+Y66vnmhne++Pzv6eCFvPq1u7JUdSnyc0RU+z099m6XMTKTjLeMSBTj3FLrfirdLHf+BVPw29LdnA79JpO4g89ciz4SYOmX61Z6mw/nHt5UsBoyjFZiGmwvm+F+NXYWPu+7KXiwUoJXedTztForIIYYY49PqO9oy2cWrdu7MjKx7P2L29wWthAOSOAiGzHXkdFQGsQ3UuZQC3BXwkpKbDFQrEU7xTlAPh7lqeARgPvnsjarZwEm41GnYEV1J3mYDn3IP+oIBWwAAZU12TrU6RQJ+9dxVuJtGZougAfcXaT029QcPXemrrOd4KnNHhlhI/TqE3T6XyqQiquZPthD9yGZbUXAwbSfZ81IQrYYTL7ODImJllMtX+MCMxo9VY7+a51aUQWyojxr6R4S84Ib6e3x9tsIQ1gLfI0XfGbf62Hhg4t50cGyuq3AgFrUEZq0fqXYonInuRb6NoGTS6eu0lWufZx0LWRyp0MRQ1ihqt0O5zhCVKugxKn1FjAmkfidAKitgFILUNi9rV6T8PhZewnKdH5SpJ33hEnoy9MOVK692a3QE94o0BunD1pQ9NYfZCugZbwr6IICUZHNDlBtkU89eqj/cMCeV6SuOgbLZjiBAkj3S323ch+N7bvVeK/kuu4ZJeYNSdmP8/ylmRfoLYRRySU1lyBsJTSWQgTgUSehsfGRUUZWY5s0eT3pwBqjOxvqgCCEMMnAs/BCnMP4p6qZ13000ikUHlwWN9IgxC0dNLg1HUC3sHxQo2iBfzKhQJVzXTyw5bZRpv1mwAWnOPJs+2dGwL6jqh+H5nLKsrxJA7HMt/PURAbOeoF2QKhz0S1fyn81DdE6UheNDfkNrC6aFCHGFnfQjd1TQLsncxZX6+2ksCWZpuiWQYm7wBqgZh53o160JFt9wpO0fRF1rvDE50d7hQjD9ya82U8qOxpTgVg+qgDY6grRfVoeYS9vNUge8LGXfMa6n85QIvBfBnYxNrUE4XTQWnw2C4Mv1YiVs1WvKfeCd4WVhK6hJHzZW0f2xY40Kh/ha33e25ql06sfnXPTHFhimQbSZjbSZwRJzsRLkrVbFKpBc3KapoUGUbvB3hjg+DWkeoEbIwCELmd7tKU/Kl8B4g67R74bbFNUjNlylpa1Hhd4jrbgX19OitzPBMISG1jHSyrSzWBd+rOM2J+oWyXmfCVJ4tcMiYUYC4Te9FL+wq3wYTMiWKU7xPosKV/xj8ZjJheD9ldpDVLhuWPYPgQeU02MOdVqIw9gXHdYOoJsrkGtVB0WnEPzaNxNGkIF6mBN6ds5iS36hqZ0lmekIC2WlBCfeydTAM8Twxq68SiULEo1lVSQzbNvaV3qoTRiCxVpm root@Yoke"
  "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVA4z8Lbsn9Uk+fo/t7Gb+L6Zti5nC1+sspXmbzU+DbbFBFEDjvrFOH1diISFwUkdBflbfMFSOjzRR+cueZtpx7pHcuFioqtkLkKx6txZkJLtL9qyJYitZzXe9Suiwr8L/FuYJmZnbYf3OCjYNXLSmj0X/7v5YM8FIknekGoZjJuv3G75fhvW2GaSCS9fipjJAbB5dsNdGEaVKdhKGjhyUOrYTqqqpBfU231Kp4DfeIPd5R04NsNffjoxuk43NNRp8d0uWTyz3H6AwVLfUHfAADjvG1/kM5G4uYzFgzQsb+Xmpkq2fXp4K1vvz0WOM+q9snwNvEDNx8hAPaypgxk/sf5ZkeuRsYRsaPVyGN1Dnqzqefff3tQD/9yRbo9D01AXoD6yVusw2aT63OQcs01XwUDXABlq+Us31wtptXV13Df+uV04TuN46BhDKVS74AdGf0fdBDTqB8OXX38r5MOGcQTDEOxxobQs4ltNyLLDLyQrL36lFPJmZQldL8H1CR/Se9vqm+sfHdX+0cSpz5i7gp2MkQWDMhYagJMPhwouL1kzjJa39GdckjWK5+zJzyOD45pUrdtXWXw0rJI2j1bDaCHeXXkLbqvnnBGgzZzMd8XASReRtNupUwwLSN4FoChGLXXtxjhB75rfr6rqzgdqWZ6y+ymjGZ7yhXXtpuUzLz8JO8hmEnDnqt3DAWyNrHd8H3VZSGLInt++/wluRvDXB08rDQ8ncZpPnngkKMzu+wkCYYncgVP/T4yWZQxiQgm5k5XTjAQFXeTuUoEGXyQF/ezdh7ZdAt3rXC5vTU1x09FRrfYNs1NNduFSTD8TQMJyxQLklMAIcmpHUben6DBC1OsuNU0ct2awfML82S5pwzZOEiwnj72wzB7J3bvgW769wJqbl1PGvvzF3tWcjFTMlYbHbJQyjIhZo2ngx9rWDsVeKXjBmoRUDLwQTVplwbIxtKrUeTTvC09YXcYbT3z+Dr8Pj5YOro9KKz/BIt9O3C4T8HetrUbOZ6qr3a4GusaCUnLlaOypOZHj1iGiDSn8GKEHVkXuZ+Wpe6fCiG4bnBEbjQXAeN8vmzlWCmV5m/i3QlS9ynEu3xv7JNu9xWJ9scJHq3OrMMJwWnd97O2GvSRtENYCW86GUb6lwUALlfDfzzQONwtW/DowcSuMDB35tZIg8QZlrloyakuxheDirjVoPzabUIP8cRxyhXGNFmwtyhNuOEsrUKZ8Mte0GzR7rbdMA2ynwRtlsz8oT5l+cCjStheuDU6iUrd1KEeSdB4gSRBqZYcM5Mu9pc/ZUvfJxihRGxtCgEPs95uD8OZMY5AoQ41Edg9fq+GMTQQFOZ9P6p1m7+cQ6HwXD+q1hNq9dPgieaObofn8BzoZIF3H+LUK0AtVpiH69zG8WGxWtiwU5efJ/GRaPQfEgG/FPn6o/v2ntnertt1lsamgOeFJfPv+M1GsJfNMNUu79FsiknOVii/QnHU+Iwd2sD42pDDbdGMqp/BIUQrQYIS3b7owUexEpgdA/pdoPY+jk1qLCDxZ9Ep1CgtfI2HCS7dDppgyfbeGMr+p5XrFodT21fwEx7YUVf6SwfSwgB/TxR0w932t7SWNDUG2PBncP5bImH8Wfc/pGhqyBKbvbquKc3uypxbLCDBTMblVQScUnLmb0HvveX6VX3kUj3j9aaY1bhfhr3cfWZk9dwnW9ienYtcR3odJBBOCc66GA8OBAYeTRgp1kfYs/NRKFbyvj708qMR3WvFDlC4VC7iEsJ8yJAgWYfcX5w5wqGlhIFrOE1SPAAfJEK root@oraclevps"
  ''command="poweroff",restrict ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAsXJjksDBWhY8TxyDJjsRpncn2XKjFs5inRymjccSGPM7gheCdldsZdt/805NykVV7PxClPJ/FuZZ5d5dUuRCqiJBS/5cFc/RFx0mFUti8MrthX7GxxSRetd5ZPxGFO1Y6KRK6Q2diedxJzuyT8Prbb3IYx56nffG3w1SSduZdh+cLmNcilv9NcBSZ9yuDhNqeFSv8Y08SSSw4HEKDtvoqJDkfeQRVAH8Ld1wp7vzKco5aoHc7teTtF0OGhL6jJGPk6MoNZQaNnbfHSEWkOwpMHdcn+JLEAY8fhJ/R6gqmwFd1+rYkT9hS++6U4jJcPRfbY8U3teA5iMJvRAEPfi+Zq9oY3zDODJkefJdw4DYDdlgcArgDyuai3d0hjB+lorvpzxFaeGt3MnI/UxgImNgpZ/tUK8J5BrhaL3XnpRWn4rDQhhJafOqAMJ2l8FIhE9xNQ/RdIkbknKIkTJOHPsemsiY54YFMqWkWs4bu4Gj7v6fNrO6+KwvAtFfYflA7Sgsr1ZMSarRZHvJMtNXLWgQay7P7iOtCYDqu57hVveWKIZ3kvhyRtagjZahzoReg+5t8Z2RDAxOXAWjBPKb/tPgK5HEqpuyvWBG9Ac9Dr0lizypSsxlvWoDzCLV2GBck48DFOxqwrwS0ra3PuOTYlsGUnT/iPTGGUKfjphM47FUM9F2SrKdzLyECGBrOpcDvlMO4xuRAtb3Uw4IEk3zgoFe5/4ZH4c0N1QgIj66x2y1hMqxDXooad0cM0mVnGsFlnaZbLJfsBmuILatmT5s6lYEkZkyInDtFFDNabyZEaq2JS6avGQ3Q198oZ7K0LOg35MRts1L4R1j5BNJHUFeUDE47y0ng25TKpjgA+jGiH67oBXHT8urBIhGOQab+FE4A/EC2mSjNKJ1ibwzX8ZwY5YerDKETXsGo6sEcTLRo45dQYnDMgTCrFNjJYGYrNpf4aSusuOM1yd+OmJAP+MKr3B3niFspDZrdkAcEPyeTByUvkZUIE8uewrtLWeXSpAtDQrsMjIDlVMbpM6mQZCOKxxtxRAwoSpJme/Ej1620LXBv9f7jo9SmiMe57YIK/VE7vGiODoNG45otmrer07z2bXi9nSSQzqbpB1bw6cPQEn6Or7ZPzIpuDygzYlZvwXIxCLls2TpQJlxYG8hiBIRcYZLDjFmf8mG+uxJC/7p1iGkrpgp8vuM8uCHoCniEdQ8uleqmaeuSvQm5Udt59fWtX4zpkFc3oBo39eQmTyFQbXOOIi3ED4kOT6jxwIpcJumzy9OVaMPWd0L4qlwel+blYgoy8xr7On4TmXMxZr+HygDiFnJJr0sLLLkKxtmRkuPRMA9E0eJCgmWIJ88V5HHvTu9qJFpNkFxXBMPr7ShltOJr09I2fjSZeVjrSiop/J5Cy36yR0hdvpcRhvQoN2HqOoP/wPSyEgTZjYZCdbezhHFPQarLNKg5xtvb4ls15eTeo30Uh4PX6ySmvr4MyKZ3JhaSlOY9giw6S3O1VPXeQ8nj26iVpHHQuA5Noj8TykSbA5kDhf6p9f1zMBCwnMdiPOObXxEibSOhS4SucanmK7QX9SLU5qtzKJaFTL5zh/mpR8tKIvRCnVWcV9aLMOFd8J/nPErI+/enFFjOp/tgLwPanlu6jip7xXt3/KL+lmCr4X5ONvKf/fWMiO2AqN6ysXF9lmLZKtLh5iRzsMUT8icf6+kYB92Mqh3BiBqOHQ4XtO544VD6weo2/TeID2gxB0vkG1J7YzRdSCChpp7sNAnitzh2TrAkRFCQYob/PzObDnZ hass@Yoke''
  ];
  users.users."luana".openssh.authorizedKeys.keys = config.users.users."root".openssh.authorizedKeys.keys;

  # Mosh
  programs.mosh.enable = true;

  # Zsh
  environment.shells = [ pkgs.zsh ];
  users.defaultUserShell = pkgs.zsh;
  programs.zsh = {
     enable = true;
     enableCompletion = true;
     autosuggestions.enable = true;
     syntaxHighlighting.enable = true;

    ohMyZsh = {
      enable = true;
      plugins = [ "git" ];
      theme = "agnoster";
    };

    shellAliases = {
      cdn = "cd ~/nixos-config";
    };
  };

  fonts.packages = [
    pkgs.powerline-fonts # zsh agnoster theme needs this
  ];

  # Packagesets
  nixpkgs.overlays = [
    inputs.merpkgs.overlays.default
    (final: prev: {
      # TODO: check if this unhardcoding of the arch in hostPlatform.config actually works
      pkgsGnu = import inputs.nixpkgs {  config.allowUnfree = config.nixpkgs.config.allowUnfree;  localSystem.system = final.stdenv.hostPlatform.system; localSystem.config = "${final.stdenv.hostPlatform.linuxArch}-unknown-linux-gnu"; config.cudaSupport = true; config.cudaVersion = "12";}; 
      # pkgsMusl = import inputs.nixpkgs { config.allowUnfree = config.nixpkgs.config.allowUnfree;  localSystem.system = final.stdenv.hostPlatform.system; localSystem.config = "${final.stdenv.hostPlatform.linuxArch}-unknown-linux-musl";}; # config.cudaSupport = true; config.cudaVersion = "12";}; 
      pkgsNoCu = import inputs.nixpkgs { config.allowUnfree = config.nixpkgs.config.allowUnfree;  localSystem.system = final.stdenv.hostPlatform.system; localSystem.config = "${final.stdenv.hostPlatform.config}"; }; # TODO: Nix ignores when I change this to musl...
      pkgsCu = import inputs.nixpkgs {  config.allowUnfree = config.nixpkgs.config.allowUnfree;  localSystem.system = final.stdenv.hostPlatform.system; localSystem.config = "${final.stdenv.hostPlatform.config}"; config.cudaSupport = true; config.cudaVersion = "12";}; # For machines without full cudaSupport enabled
      pkgsOld = import inputs.nixpkgs-old {  config.allowUnfree = config.nixpkgs.config.allowUnfree;  localSystem.system = final.stdenv.hostPlatform.system; localSystem.config = "${final.stdenv.hostPlatform.linuxArch}-unknown-linux-musl"; config.cudaSupport = true; config.cudaVersion = "12";};
    })

    #(final: prev: {
    #  libimobiledevice = prev.libimobiledevice.overrideAttrs {
    #   patches = [
    #    (pkgs.fetchpatch {
    #      name = "1619.patch";
    #      url = "https://github.com/libimobiledevice/libimobiledevice/pull/1619.patch";
    #      hash = "sha256-XpeGOF2KRRmXfIXFtt+5Lyg3bSJhaPnLPbTZeklil64=";
    #    })
    #   ];
    #  };
    #  
    #  upower = prev.upower.overrideAttrs {
    #   checkPhase = "echo awawa";
    #  };
    #  power-profiles-daemon = prev.power-profiles-daemon.overrideAttrs {
    #   checkPhase = "echo awawa";
    #  };
    #})
  ];

}

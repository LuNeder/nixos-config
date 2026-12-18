{pkgs, ...}: {
  services.minecraft-servers.servers.vanilla = {
    enable = true;
    enableReload = true;
    whitelist = import ../../whitelist.nix;
    operators = import ../../ops.nix;
    package = pkgs.paperServers.paper-26_4;
    jvmOpts = ((import ../../aikar-flags.nix) "2G") + "-Dpaper.disableChannelLimit=true";
    serverProperties = {
      server-port = 25571;
      online-mode = false;
      enforce-secure-profile = false;
      enable-rcon = false;
      enforce-secure-profiles = false;
      motd = "The Gay Mermaid's Vanilla+ Server";
    };
    files = {
      "config/paper-global.yml".value = {
        proxies.bungee-cord = {
          enabled = true;
          online-mode = true;
          proxy-protocol = true;
        };
      };
      "bukkit.yml".value = {
        settings.shutdown-message = "Servidor fechado (provavelmente reiniciando).";
      };
      "spigot.yml".value = {
        settings.bungeecord = true; # Legacy Velocity proxying
        messages = {
          whitelist = "Você não está na whitelist!";
          unknown-command = "Comando desconhecido.";
          restart = "Servidor reiniciando.";
        };
      };
      "plugins/ViaVersion/config.yml".value = {
        checkforupdates = false;
      };
      "plugins/LuckPerms/config.yml".value = {
        server = "vanilla";
        storage-method = "mysql";
        data = {
          address = "127.0.0.1";
          database = "minecraft";
          username = "minecraft";
          password = "@DATABASE_PASSWORD@";
          table-prefix = "luckperms_";
        };
        messaging-service = "sql";
      };
      "plugins/AxGraves/config.yml".value = {
        update-notifier.enabled = false;
        despawn-time-seconds = -1;
      };
      "plugins/ReplenishPlusPlus/config.yml".value = {
        checkUpdates = false;
        requirePlayerSeed = false;
        directPickup = false;
      };
    };
    symlinks = {
      "plugins/ViaVersion.jar" = pkgs.fetchurl rec {
        pname = "ViaVersion";
        version = "5.13.2";
        url = "https://github.com/ViaVersion/${pname}/releases/download/${version}/${pname}-${version}.jar";
        hash = "sha256-iScvk2vCJIoDKaNZYvHY71bOD7TxurID7LYUVQL03AA=";
      };
      "plugins/ViaBackwards.jar" = pkgs.fetchurl rec {
        pname = "ViaBackwards";
        version = "5.13.2";
        url = "https://github.com/ViaVersion/${pname}/releases/download/${version}/${pname}-${version}.jar";
        hash = "sha256-X6IFwfydLIdVO66e9vl6FRn0wXxxtUOK5YpGrA5gDcA=";
      };
      "plugins/LuckPerms.jar" = let
        build = "1683";
      in
        pkgs.fetchurl rec {
          pname = "LuckPerms";
          version = "5.5.96";
          url = "https://download.luckperms.net/${build}/bukkit/loader/${pname}-Bukkit-${version}.jar";
          hash = "sha256-dDTM2ead2EQ/bI/xQR9UyGkFjsbQSc/OyFZYnFf24Mw";
        };
      "plugins/VillagerInABukkit.jar" = pkgs.fetchurl rec {
        pname = "VillagerInABukkit";
        url = "https://cdn.modrinth.com/data/IAvnm8Mq/versions/f3KfjRWd/VillagerInABukkit-paper-1.6.2.jar?mr_download_reason=standalone";
        hash = "sha256-zuMbD91N1xjXm6EziBI+vFq4V4Arp39DKl1gVAjCOIM=";
      };
      "plugins/SkinsRestorer.jar" = pkgs.fetchurl rec {
        pname = "SkinsRestorer";
        url = "https://cdn.modrinth.com/data/TsLS8Py5/versions/kDI5xf0m/SkinsRestorer.jar?mr_download_reason=standalone";
        hash = "sha256-0OOdi7IDLlOiPvnJ/Bm8K40MCKEw4op3qXVAibShzMM==";
      };
      "plugins/bluemap.jar" = pkgs.fetchurl rec { # 8100
        pname = "bluemap";
        url = "https://cdn.modrinth.com/data/swbUV1cr/versions/wTJt3v7t/bluemap-5.31-paper.jar?mr_download_reason=standalone";
        hash = "sha256-FhtgAap0agR7xC9JOMf1TVW+xD84ARQAKmzkZSLozJo=";
      };
      "plugins/FreedomChat.jar" = pkgs.fetchurl rec {
        pname = "FreedomChat";
        url = "https://cdn.modrinth.com/data/MubyTbnA/versions/f3ECPGIy/FreedomChat-Paper-1.7.11.jar?mr_download_reason=standalone";
        hash = "sha256-WXs5shqFNPVNcsaPhaMm3BpamuMyxFvXjtodDZhQu2A=";
      };
      "plugins/BedrockSkinRestorer.jar" = pkgs.fetchurl rec {
        pname = "BedrockSkinRestorer";
        url = "https://cdn.modrinth.com/data/ST76Q4is/versions/m8MPsoNV/BedrockSkinRestorer%5B1.0.5%5D.jar?mr_download_reason=standalone";
        hash = "sha256-GQSULG3rMF1AnpyfvVhcH1LZC2wvd4P+Cz27nOvjlDY=";
      };
      "plugins/simpletpa.jar" = pkgs.fetchurl rec {
        pname = "simpletpa";
        url = "https://cdn.modrinth.com/data/MpPUdJdc/versions/TA1yAaAB/simpletpa-1.8.jar?mr_download_reason=standalone";
        hash = "sha256-4TZq+UMhrMayvPQW74KxTa4ZCrVmPU4osOQ7Uv6KQ4g=";
      };
      "plugins/ChunkLoader.jar" = pkgs.fetchurl rec {
        pname = "ChunkLoader";
        url = "https://cdn.modrinth.com/data/muS1ZQvT/versions/L033gp84/ChunkLoader-1.0.7.jar?mr_download_reason=standalone";
        hash = "sha256-PFYzYzXSAMJ1XAlSPDNoWq4R6eftBzoNkddkOZvXUw0=";
      };
      "plugins/ReplenishPlusPlus.jar" = pkgs.fetchurl rec {
        pname = "ReplenishPlusPlus";
        url = "https://cdn.modrinth.com/data/9rWJrVZX/versions/Dkzq2vje/ReplenishPlusPlus-7.0.2%2Bbuild.312-9b48d91-mc26.3-papermc.jar?mr_download_reason=standalonee";
        hash = "sha256-wsOcaLEzgdU1FHnpHnD5674HO1GhaJEX2LtWE+0i+m4=";
      };
      "plugins/veinminer.jar" = pkgs.fetchurl rec { # /veinminer settings mustSneak true
        pname = "veinminer";
        url = "https://cdn.modrinth.com/data/OhduvhIc/versions/SFHXVWPw/veinminer-paper-2.14.1.jar?mr_download_reason=standalone";
        hash = "sha256-MDsbOvPk0Z0TwBVfWe0H6GBu7g+to3HogMNetdz1fLI=";
      };
      "plugins/AxGraves.jar" = pkgs.fetchurl rec {
        pname = "AxGraves";
        url = "https://cdn.modrinth.com/data/Cz6msz34/versions/QWxqif3j/AxGraves-1.34.0.jar?mr_download_reason=standalone";
        hash = "sha256-0UHoW8ODi858bVJnDFHzIJzID5l8Bc+L2VAinbaqcyA=";
      };
      "plugins/Plan.jar" = pkgs.fetchurl rec { # 8804
        pname = "Plan";
        url = "https://cdn.modrinth.com/data/wJQfHhxh/versions/ujwLQDzH/Plan-5.9-dev-build-3945.jar?mr_download_reason=standalone";
        hash = "sha256-MmKYqGyxuUX9yyoKf6BYvyKfre8awg9k8UcOd73U9Xo=";
      };
      "plugins/UndyingPets.jar" = pkgs.fetchurl rec {
        pname = "UndyingPets";
        url = "https://cdn.modrinth.com/data/AVhwYiSD/versions/RSotxfFl/Undying%20Pets-1.0.0.1.jar?mr_download_reason=standalone";
        hash = "sha256-vWc+bqBPahxwBQ0TaMTJvcCYpf8ArPgiHLDQCVWduts=";
      };
      "plugins/MobHealth.jar" = pkgs.fetchurl rec {
        pname = "MobHealth";
        url = "https://cdn.modrinth.com/data/VLCY8WJF/versions/hK5BZUvL/MobHealth-2.0.3.jar?mr_download_reason=standalone";
        hash = "sha256-I5lN1INR3ApqJC50gLhAIXJC4Ea9cF4IcoIj/IIqmfw=";
      };
      "plugins/lock-end.jar" = pkgs.fetchurl rec {
        pname = "lock-end";
        url = "https://cdn.modrinth.com/data/rSEEI32A/versions/RdTHNP3p/lock-end-4.1.0.jar?mr_download_reason=standalone";
        hash = "sha256-D9/mQ2OhpBYQVEWFC1ss0WdZRkwhdRNSy9HGdD8Dr74=";
      };
      "plugins/SmartInventory.jar" = pkgs.fetchurl rec { # double click on empty space to sort
        pname = "SmartInventory";
        url = "https://cdn.modrinth.com/data/nSYXpKTb/versions/N5n7zwPX/SmartInventory-1.6.jar?mr_download_reason=standalone";
        hash = "sha256-1qjeEkYAjf6pFnX7nbeZhOWo51Qnks+z80yvr5uYCr4=";
      };
      "plugins/RedstoneProtect.jar" = pkgs.fetchurl rec {
        pname = "RedstoneProtect";
        url = "https://cdn.modrinth.com/data/97HrDxDx/versions/kBYm7u8M/RedstoneProtect-1.0.1-P.jar?mr_download_reason=standalone";
        hash = "sha256-FuDRA+NWlxQcUiQtkPL63trlYXG8QQbZf7USiDjL1Hs=";
      };
      "plugins/jreiproxyserver.jar" = pkgs.fetchurl rec { # Allow JEI
        pname = "jreiproxyserver";
        url = "https://cdn.modrinth.com/data/YZH9K7m0/versions/2PYpO2f4/jreiproxyserver-26.3.1.jar?mr_download_reason=standalone";
        hash = "sha256-Cd+uQIfWIcQ/vQ5lBzG3EZ844gLa3ZhXoa/9KfFbQ2E=";
      };
      "plugins/ClickMobs.jar" = pkgs.fetchurl rec {
        pname = "ClickMobs";
        url = "https://cdn.modrinth.com/data/tRdRT5jS/versions/tte1UNeO/ClickMobs-paper-1.3.1.jar?mr_download_reason=standalone";
        hash = "sha256-Ft3sJ6YdzwqrK9e39ob2gqD0lk5lUFHy0xWEL6bjtRE=";
      };
      "plugins/HuskHomes.jar" = pkgs.fetchurl rec {
        pname = "HuskHomes";
        url = "https://cdn.modrinth.com/data/J6U9o3JG/versions/RLBXWcoP/HuskHomes-Paper-4.11.2.jar?mr_download_reason=standalone";
        hash = "sha256-YVKBSWAeYitibn4rGwm0Zt+UUJcmF6U+N6AD/DgUt8o==";
      };
      "plugins/armor-hider.jar" = pkgs.fetchurl rec {
        pname = "armor-hider";
        url = "https://cdn.modrinth.com/data/GgG2my3y/versions/nCpvODfD/armor-hider-paper-0.17.0%2Bpaper.jar?mr_download_reason=standalonee";
        hash = "sha256-zyWckTNfrzwFYk2LcqHtCQo9HB2wWKaYYcUcW+cX1R0==";
      };
      "plugins/waystones.jar" = pkgs.fetchurl rec {
        pname = "waystones";
        url = "https://cdn.modrinth.com/data/VS60FMY7/versions/OzRJZsgO/waystones-1.5.jar?mr_download_reason=standalone";
        hash = "sha256-61SpYuuSjxZgDYVFCtQ/dgMnCEbWIgT/tqi31qtedDw=";
      };
    };
  };
}

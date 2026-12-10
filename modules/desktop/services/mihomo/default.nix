{ config, ... }:

{
  sops.templates."mihomo.yaml" = {
    owner = "nonplay";
    content = ''
      mixed-port: 7890
      allow-lan: false
      mode: rule
      log-level: info
      ipv6: false
      external-controller: 127.0.0.1:9090

      tun:
        enable: true
        stack: gvisor
        auto-route: true
        auto-detect-interface: true
        dns-hijack:
          - any:53
          - tcp://any:53

      dns:
        enable: true
        ipv6: false
        enhanced-mode: fake-ip
        fake-ip-range: 198.18.0.1/16
        listen: 0.0.0.0:1053
        default-nameserver:
          - 1.1.1.1
          - 8.8.8.8
        nameserver:
          - https://1.1.1.1/dns-query
          - https://8.8.8.8/dns-query
        proxy-server-nameserver:
          - https://1.1.1.1/dns-query
          - https://8.8.8.8/dns-query
        direct-nameserver:
          - https://77.88.8.8/dns-query
        nameserver-policy:
          '+.google.com': '111.88.96.50'
          '*.google.com': '111.88.96.50'
        fake-ip-filter:
          - "*.lan"
          - "+.local"

      sniffer:
        enable: true
        force-dns-mapping: true
        parse-pure-ip: true
        override-destination: true
        sniff:
          TLS:
            ports: [443, 8443]
          HTTP:
            ports: [80]
          QUIC:
            ports: [443]
        skip-domain:
          - '+.push.apple.com'
          - 'dns.google'

      proxy-providers:
        xctrl:
          type: http
          url: "${config.sops.placeholder."home/mihomo/xctrl"}"
          interval: 86400
          path: ./providers/xctrl.yaml
          override:
            additional-prefix: "[xctrl] "
          health-check:
            enable: true
            url: https://www.gstatic.com/generate_204
            interval: 300

        wiyba:
          type: http
          url: "${config.sops.placeholder."home/mihomo/wiyba"}"
          interval: 86400
          path: ./providers/wiyba.yaml
          override:
            additional-prefix: "[wiyba] "
          health-check:
            enable: true
            url: https://www.gstatic.com/generate_204
            interval: 300

      proxy-groups:
        - name: PROXY
          type: select
          use:
            - xctrl
            - wiyba
        - name: AUTO
          type: url-test
          use:
            - xctrl
            - wiyba
          url: https://www.gstatic.com/generate_204
          interval: 300
        - name: PROXY-UDP
          type: select
          use:
            - xctrl
          filter: "udp"
        - name: XCTRL
          type: select
          use:
            - xctrl

      rule-providers:
        private-domains:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/private.mrs
          path: ./ruleset/geosite-private.mrs
          proxy: PROXY
          interval: 2592000
        category-ru:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/category-ru.mrs
          path: ./ruleset/category-ru.mrs
          proxy: PROXY
          interval: 86400
        whitelist:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/whitelist.mrs
          path: ./ruleset/whitelist.mrs
          proxy: PROXY
          interval: 86400
        microsoft:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/microsoft.mrs
          path: ./ruleset/microsoft.mrs
          proxy: PROXY
          interval: 86400
        apple:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/apple.mrs
          path: ./ruleset/apple.mrs
          proxy: PROXY
          interval: 86400
        google-play:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/google-play.mrs
          path: ./ruleset/google-play.mrs
          proxy: PROXY
          interval: 86400
        epicgames:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/epicgames.mrs
          path: ./ruleset/epicgames.mrs
          proxy: PROXY
          interval: 86400
        origin:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/origin.mrs
          path: ./ruleset/origin.mrs
          proxy: PROXY
          interval: 86400
        riot:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/riot.mrs
          path: ./ruleset/riot.mrs
          proxy: PROXY
          interval: 86400
        escapefromtarkov:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/escapefromtarkov.mrs
          path: ./ruleset/escapefromtarkov.mrs
          proxy: PROXY
          interval: 86400
        steam:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/steam.mrs
          path: ./ruleset/steam.mrs
          proxy: PROXY
          interval: 86400
        twitch:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/twitch.mrs
          path: ./ruleset/twitch.mrs
          proxy: PROXY
          interval: 86400
        pinterest:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/pinterest.mrs
          path: ./ruleset/pinterest.mrs
          proxy: PROXY
          interval: 86400
        faceit:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/faceit.mrs
          path: ./ruleset/faceit.mrs
          proxy: PROXY
          interval: 86400
        win-spy:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/win-spy.mrs
          path: ./ruleset/win-spy.mrs
          proxy: PROXY
          interval: 86400
        category-ads:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/category-ads.mrs
          path: ./ruleset/category-ads.mrs
          proxy: PROXY
          interval: 86400
        torrent-domains:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/mihomo/torrent.mrs
          path: ./ruleset/torrent-domains.mrs
          proxy: PROXY
          interval: 86400
        private-ips:
          type: http
          behavior: ipcidr
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geoip/release/mihomo/private.mrs
          path: ./ruleset/geoip-private.mrs
          proxy: PROXY
          interval: 2592000
        direct-ips:
          type: http
          behavior: ipcidr
          format: mrs
          url: https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geoip/release/mihomo/direct.mrs
          path: ./ruleset/direct-ips.mrs
          proxy: PROXY
          interval: 86400
        telegram-ips:
          type: http
          behavior: ipcidr
          format: mrs
          url: https://raw.githubusercontent.com/runetfreedom/russia-blocked-geoip/release/mrs/telegram.mrs
          path: ./ruleset/telegram-ips.mrs
          proxy: PROXY
          interval: 86400
        torrent-clients:
          type: http
          behavior: classical
          format: yaml
          url: https://raw.githubusercontent.com/legiz-ru/mihomo-rule-sets/main/other/torrent-clients.yaml
          path: ./ruleset/torrent-clients.yaml
          proxy: PROXY
          interval: 86400
        games:
          type: http
          behavior: classical
          format: yaml
          url: https://raw.githubusercontent.com/roscomvpn/custom-category/release/mihomo/games.yaml
          path: ./ruleset/games.yaml
          proxy: PROXY
          interval: 86400
        ru-apps:
          type: http
          behavior: classical
          format: yaml
          url: https://raw.githubusercontent.com/roscomvpn/custom-category/release/mihomo/ru-apps.yaml
          path: ./ruleset/ru-apps.yaml
          proxy: PROXY
          interval: 86400

        spotify:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@meta/geo/geosite/spotify.mrs
          path: ./ruleset/geosite-spotify.mrs
          proxy: PROXY
          interval: 86400
        rutracker:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@meta/geo/geosite/rutracker.mrs
          path: ./ruleset/geosite-rutracker.mrs
          proxy: PROXY
          interval: 86400
        openai:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@meta/geo/geosite/openai.mrs
          path: ./ruleset/geosite-openai.mrs
          proxy: PROXY
          interval: 86400
        anthropic:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@meta/geo/geosite/anthropic.mrs
          path: ./ruleset/geosite-anthropic.mrs
          proxy: PROXY
          interval: 86400
        github:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@meta/geo/geosite/github.mrs
          path: ./ruleset/geosite-github.mrs
          proxy: PROXY
          interval: 86400
        youtube:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@meta/geo/geosite/youtube.mrs
          path: ./ruleset/geosite-youtube.mrs
          proxy: PROXY
          interval: 86400
        twitter:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@meta/geo/geosite/twitter.mrs
          path: ./ruleset/geosite-twitter.mrs
          proxy: PROXY
          interval: 86400
        whatsapp:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@meta/geo/geosite/whatsapp.mrs
          path: ./ruleset/geosite-whatsapp.mrs
          proxy: PROXY
          interval: 86400
        tiktok:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@meta/geo/geosite/tiktok.mrs
          path: ./ruleset/geosite-tiktok.mrs
          proxy: PROXY
          interval: 86400
        instagram:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@meta/geo/geosite/instagram.mrs
          path: ./ruleset/geosite-instagram.mrs
          proxy: PROXY
          interval: 86400
        supercell:
          type: http
          behavior: domain
          format: mrs
          url: https://cdn.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@meta/geo/geosite/supercell.mrs
          path: ./ruleset/geosite-supercell.mrs
          proxy: PROXY
          interval: 86400

      rules:
        # SSH Servers
        - DOMAIN,stockholm.bxteam.org,DIRECT
        - DOMAIN-SUFFIX,xctrl,XCTRL

        # --- Blocking (highest priority) ---
        - RULE-SET,private-ips,DIRECT,no-resolve
        - RULE-SET,private-domains,DIRECT
        - RULE-SET,win-spy,REJECT-DROP

        # --- Discord: real-time media only ---
        - AND,((NETWORK,udp),(IP-CIDR,66.22.192.0/18,no-resolve)),PROXY-UDP
        - AND,((NETWORK,udp),(PROCESS-NAME,Discord)),PROXY-UDP
        - AND,((NETWORK,udp),(PROCESS-NAME,DiscordCanary)),PROXY-UDP
        - AND,((NETWORK,udp),(PROCESS-NAME,DiscordPTB)),PROXY-UDP
        - AND,((NETWORK,udp),(PROCESS-NAME,Vesktop)),PROXY-UDP
        - AND,((NETWORK,udp),(PROCESS-NAME,Discord.exe)),PROXY-UDP
        - AND,((NETWORK,udp),(PROCESS-NAME,DiscordDevelopment.exe)),PROXY-UDP
        - AND,((NETWORK,udp),(PROCESS-NAME,DiscordCanary.exe)),PROXY-UDP
        - AND,((NETWORK,udp),(PROCESS-NAME,DiscordPTB.exe)),PROXY-UDP

        # --- Discord: everything else ---
        - IP-CIDR,66.22.192.0/18,PROXY,no-resolve
        - DOMAIN-SUFFIX,discord.gg,PROXY
        - DOMAIN-SUFFIX,discord.com,PROXY
        - DOMAIN-SUFFIX,discord.media,PROXY
        - DOMAIN-SUFFIX,discordapp.com,PROXY
        - DOMAIN-SUFFIX,discordapp.net,PROXY

        # --- Through proxy ---
        - PROCESS-NAME,Update.exe,PROXY
        - PROCESS-NAME,Telegram.exe,PROXY
        - RULE-SET,telegram-ips,PROXY,no-resolve
        - RULE-SET,spotify,PROXY
        - RULE-SET,rutracker,PROXY
        - RULE-SET,openai,PROXY
        - RULE-SET,anthropic,PROXY
        - RULE-SET,github,PROXY
        - RULE-SET,youtube,PROXY
        - RULE-SET,twitter,PROXY
        - RULE-SET,whatsapp,PROXY
        - RULE-SET,tiktok,PROXY
        - RULE-SET,instagram,PROXY
        - RULE-SET,supercell,PROXY

        # --- GAMES (DIRECT — without VPN) ---
        - RULE-SET,epicgames,DIRECT
        - RULE-SET,origin,DIRECT
        - RULE-SET,riot,DIRECT
        - RULE-SET,escapefromtarkov,DIRECT
        - RULE-SET,steam,DIRECT
        - RULE-SET,faceit,DIRECT
        - RULE-SET,games,DIRECT

        # --- DIRECT ---
        - RULE-SET,torrent-domains,DIRECT
        - RULE-SET,torrent-clients,DIRECT
        - RULE-SET,twitch,DIRECT
        - RULE-SET,microsoft,DIRECT
        - RULE-SET,apple,DIRECT
        - RULE-SET,google-play,DIRECT
        - RULE-SET,pinterest,DIRECT
        - RULE-SET,category-ru,DIRECT
        - RULE-SET,whitelist,DIRECT
        - RULE-SET,ru-apps,DIRECT
        - RULE-SET,direct-ips,DIRECT
        - DOMAIN-SUFFIX,azureedge.net,DIRECT

        # --- UDP ---
        - AND,((NETWORK,udp),(DST-PORT,443),(DOMAIN-REGEX,.)),REJECT-DROP
        - NETWORK,udp,PROXY-UDP

        # Fallback
        - MATCH,PROXY
    '';
  };

  services.mihomo = {
    enable = true;
    tunMode = true;
    processesInfo = true;
    configFile = config.sops.templates."mihomo.yaml".path;
  };
}

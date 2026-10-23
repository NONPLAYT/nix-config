[
  {
    name = "stockholm";
    flag = "🇸🇪";
    fqdn = "stockholm.bxteam.org";
    reality = {
      sni = "stockholm.bxteam.org";
      dest = "127.0.0.1:443";
    };
    bandwidth = {
      node = 200;
      up = 50;
      down = 100;
    };
    inbounds = [
      { group = "personal"; port = 8443; path = "/static/media"; }
      { group = "personal"; protocol = "hysteria"; port = 443; }
    ];
  }
  {
    name = "vega";
    flag = "";
    fqdn = "notes.bxteam.org";
    reality = {
      sni = "notes.bxteam.org";
      dest = "127.0.0.1:443";
    };
    bandwidth = {
      node = 200;
      up = 50;
      down = 100;
    };
    inbounds = [
      { group = "vega"; port = 8443; path = "/static/media"; }
      { group = "vega"; protocol = "hysteria"; port = 443; }
    ];
  }
]

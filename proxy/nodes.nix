[
  {
    name = "stockholm";
    flag = "🇸🇪";
    fqdn = "stockholm.bxteam.org";
    bandwidth = {
      node = 200;
      up = 20;
      down = 50;
    };
    inbounds = [
      { group = "personal"; port = 443; path = "/static/media"; }
      { group = "personal"; protocol = "hysteria"; port = 443; }
    ];
  }
  {
    name = "vega";
    flag = "";
    fqdn = "notes.bxteam.org";
    bandwidth = {
      node = 200;
      up = 20;
      down = 50;
    };
    inbounds = [
      { group = "vega"; port = 443; path = "/static/media"; }
      { group = "vega"; protocol = "hysteria"; port = 443; }
    ];
  }
]

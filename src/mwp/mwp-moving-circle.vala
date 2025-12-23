namespace MvCircle {
	const uint NMARK = 36;

	public enum Source {
		NONE,
		GCS,
		HOME,
		VEHICLE
	}

	uint8 state;

	Source check() {
		double lat = 0;
		double lon = 0;
		if (Mwp.conf.rrcolour != null && Mwp.conf.rrcolour != "") {
			if (Mwp.conf.radar_alert_range > 0 && Mwp.conf.radar_alert_altitude > 0) {
				bool haveloc = GCS.get_location(out lat, out lon); // always wins
				if (haveloc) {
					return Source.GCS;
				} else if ((Mwp.msp.available || Mwp.replayer != Mwp.Player.NONE) && Mwp.msp.td.gps.fix > 1) {
					return Source.VEHICLE;
				} else if(HomePoint.is_valid()) {
					haveloc = HomePoint.get_location(out lat, out lon);
					if (haveloc) {
						return Source.HOME;
					}
				}
			}
		}
		return Source.NONE;
	}

	void update(double clat, double clon) {
		if (Gis.mc_layer != null) {
			double rng = Mwp.conf.radar_alert_range / 1852.0;
			var mclist =  Gis.mc_layer.get_nodes();
			uint i = 0;
			uint nmark = mclist.length();
			for (unowned GLib.List<weak Shumate.Location> lp = mclist.first(); lp != null; lp = lp.next) {
				unowned Shumate.Location m = lp.data as Shumate.Location;
				double nlat;
				double nlon;
				double ang;
				ang = 360.0 * i / nmark;
				Geo.posit(clat,clon, ang, rng ,out nlat, out nlon);
				m.latitude = nlat;
				m.longitude = nlon;
				i++;
			}
		}
	}

	void generate(double clat, double clon) {
            if (Gis.mc_layer != null) {
                uint nmark = NMARK;
                double rng = Mwp.conf.radar_alert_range / 1852.0;
                for(var i = 0; i < nmark; i++) {
                    double nlat;
                    double nlon;
                    double ang;
                    ang = 360.0 * i / nmark;
                    var mk = new Shumate.Coordinate();
                    Geo.posit(clat,clon, ang, rng ,out nlat, out nlon);
                    mk.set_location (nlat, nlon);
                    Gis.mc_layer.add_node(mk);
                }
                Gis.mc_layer.set_closed(true);
            } else {
                MWPLog.message("ERROR: generate null moving circle (see setting)\n");
            }
	}

    void clear_or() {
        var nres = check();
        if(nres != MvCircle.Source.NONE) {
            Radar.set_astatus();
            draw(Radar.lat, Radar.lon);
        } else {
            clear();
        }
    }

    void clear() {
        Gis.mc_layer.remove_all();
        state = 1;
    }

    void remove_ring() {
        if (Gis.mc_layer != null) {
            clear();
            Gis.map.remove_layer(Gis.mc_layer);
            Gis.mc_layer = null;
            state = 0;
        }
    }

	private Gdk.RGBA check_colour() {
		var rcstr = ColourParse.parse_colour(Mwp.conf.rrcolour);
		if(rcstr == null) {
			rcstr = "hotpink";
		}
		var rcol = Gdk.RGBA();
		rcol.parse(rcstr);
		return rcol;
	}

	void init() {
		var rcol = check_colour();
		remove_ring();
		if(rcol.alpha != 0.0f) {
			Gis.mc_layer = new Shumate.PathLayer(Gis.map.viewport);
			Gis.map.insert_layer_behind(Gis.mc_layer, Gis.mp_layer);
			Gis.mc_layer.set_stroke_color(rcol);
			Gis.mc_layer.set_stroke_width (2);
			var llist = new List<uint>();
			llist.append(10);
			llist.append(5);
			Gis.mc_layer.set_dash(llist);
			Mwp.conf.settings.changed.connect((s) =>  {
					if(s == "radar-range-colour") {
						var ncol = check_colour();
						Gis.mc_layer.set_stroke_color(ncol);
					}
				});
		}
	}

    void draw(double clat, double clon) {
        if(Gis.mc_layer == null) {
            init();
            state = 1;
        }
        if(state == 1) {
            generate(clat, clon);
            state = 2;
        } else {
            update(clat, clon);
        }
    }
}

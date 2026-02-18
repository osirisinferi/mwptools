public struct LocData {
	double lat;
	double lon;
	MapUtils.BoundingBox bb;
	string ltype;
	string title;
	int zoom;
}

public class GeoSearchWindow : Adw.Window {
	LocData []ld;
	Gtk.Button sbutton;
	Gtk.Entry entry;
	Gtk.ProgressBar pbar;
	Gtk.Label errlab;

	public GeoSearchWindow() {
		ld = {};
		title = "Geo Search";
		default_width = 720;
		set_transient_for(Mwp.window);
		var tbox = new Adw.ToolbarView();
		var headerBar = new Adw.HeaderBar();
		tbox.add_top_bar(headerBar);
		var grid = new Gtk.Grid();
		grid.column_spacing = 4;
		grid.row_spacing = 4;
		var btnbox = new Gtk.Box(Gtk.Orientation.HORIZONTAL, 2);
		var l0 = new Gtk.Label("<b>Query</b>");
		l0.use_markup = true;
		l0.hexpand = false;
		grid.attach (l0, 0, 0);
		entry = new Gtk.Entry();
		entry.placeholder_text = "field1+field2+fieldN";
		entry.hexpand=true;
		grid.attach (entry, 1, 0);
		sbutton = new Gtk.Button.with_label("Search");
		sbutton.halign = Gtk.Align.END;
		sbutton.hexpand = true;
		btnbox.hexpand = true;
		btnbox.append(sbutton);
		btnbox.add_css_class("toolbar");
		tbox.add_bottom_bar(btnbox);
		tbox.set_content(grid);

		sbutton.clicked.connect(() => {
				execute_search();
			});
		entry.activate.connect(() => {
				execute_search();
			});

		entry.changed.connect(() => {
				errlab.visible = false;
			});

		var urllab = new Gtk.Label(null);
		urllab.set_markup("Search by <a href=\"https://nominatim.org/release-docs/latest/api/Search/\" title=\"Nominatim\">Nominatim</a>");
		urllab.xalign = 1.0f;
		grid.attach(urllab,1, 2);

		pbar = new Gtk.ProgressBar();
		pbar.text = "Searching ...";
		pbar.show_text = true;
		grid.attach(pbar,1, 1);
		pbar.visible = false;

		errlab = new Gtk.Label(null);
		errlab.add_css_class("error");
		grid.attach(errlab,1, 3, 2);
		errlab.visible = false;

		set_content(tbox);
	}

	private void execute_search() {
		if(entry.text.length > 0) {
			uint tid = 0;
			sbutton.sensitive = false;
			pbar.visible = true;
			tid = Timeout.add(200, () => {
					pbar.pulse();
					return true;
				});

			this.perform_search.begin(entry.text, (obj,res) => {
					this.perform_search.end(res);
					sbutton.sensitive = true;
					Source.remove(tid);
					tid = 0;
					pbar.visible = false;
				});
		}
	}

	async bool perform_search(string s) {
		string? emsg = null;
		bool res = false;
		var es = Uri.escape_string (s);
		StringBuilder sb = new StringBuilder("https://nominatim.openstreetmap.org/search?q=");
		sb.append(es);
		sb.append("&format=jsonv2");
		var uri = sb.str;

		var session = new Soup.Session ();
		var msg = new Soup.Message ("GET", uri);
		msg.get_request_headers().append("User-Agent", "mwp-find_my_place 0.1");
		try {
			var byt = yield session.send_and_read_async (msg, Priority.DEFAULT, null);
			if (msg.status_code == 200) {
				var u = Bytes.unref_to_data(byt);
				u[byt.length] = 0;
				show_result((string)u);
				if (ld.length > 0) {
					display_result();
					res = true;
				} else {
					emsg = "Query returned no results";
				}
			} else {
				emsg = "Network error %s %u %s".printf(uri, msg.status_code, msg.reason_phrase);
			}
		} catch (Error e) {
			emsg = "Network error: %s %s".printf(uri, e.message);
		}
		if (res == false) {
			if(emsg != null) {
				MWPLog.message("GeoSearch %s\n", emsg);
			} else {
				emsg = "Unknown error";
			}
			errlab.label = emsg;
			errlab.visible = true;
		}
		return res;
	}

	private void display_result() {
		var w = new Adw.Window();
		var vbox = new Gtk.Box (Gtk.Orientation.VERTICAL, 0);
		var header_bar = new Adw.HeaderBar();

		w.title = "Geo Search Results";
		w.set_transient_for(this);
		var lbox = new Gtk.ListBox();
		foreach (var ir in ld) {
			var lb = new Gtk.ListBoxRow();
			var str = "%s\nType: %s\nCentre: %f %f\nBounding Box: ll=(%f, %f) ur=(%f, %f), Zoom=%d\n".printf(ir.title, ir.ltype, ir.lat, ir.lon, ir.bb.minlat, ir.bb.minlon, ir.bb.maxlat, ir.bb.maxlon, ir.zoom);
			var sval = new Gtk.Label(str);
			sval.xalign = 0;
			lb.set_child(sval);
			lbox.append(lb);
		}
		vbox.append(header_bar);
		var sw = new Gtk.ScrolledWindow ();
        sw.set_policy (Gtk.PolicyType.AUTOMATIC, Gtk.PolicyType.AUTOMATIC);
		sw.propagate_natural_height = true;
		sw.propagate_natural_width = true;

		sw.set_child (lbox);
        sw.hexpand = true;
        sw.vexpand = true;
		vbox.append(sw);
		lbox.row_activated.connect((row)  => {
				var i = row.get_index();
				MapUtils.centre_on(ld[i].lat, ld[i].lon, ld[i].zoom);
				Mwp.set_pos_label(Mwp.clat, Mwp.clon);
				w.close();
				this.close();
			});
		w.set_content(vbox);
		w.present();
	}

	private void show_result(string js) {
		LocData [] res = {};
		try {
			var parser = new Json.Parser ();
			parser.load_from_data (js);
			var ra = parser.get_root ().get_array ();
			foreach (var node in ra.get_elements ()) {
				var obj = node.get_object ();
				if(obj.has_member("display_name") &&
				   obj.has_member("lat") &&
				   obj.has_member("lon") &&
				   obj.has_member("type") &&
				   obj.has_member("boundingbox")) {
					LocData l = {};
					l.title = obj.get_string_member ("display_name");
					l.lat = double.parse(obj.get_string_member ("lat"));
					l.lon = double.parse(obj.get_string_member ("lon"));
					l.ltype = obj.get_string_member ("type");
					var bba = obj.get_array_member("boundingbox");
					bba.foreach_element ((a,i,n) => {
							var vstr = (string)n.get_string();
							switch (i) {
							case 0:
								l.bb.minlat = double.parse(vstr);
								break;
							case 1:
								l.bb.maxlat = double.parse(vstr);
								break;
							case 2:
								l.bb.minlon = double.parse(vstr);
								break;
							case 3:
								l.bb.maxlon = double.parse(vstr);
								break;
							}
						});
					l.zoom = MapUtils.evince_zoom(l.bb);
					res += l;
				}
			}
		} catch (Error e) {
			stderr.printf ("err: %s\n", e.message);
		}
		ld = res;
	}
}

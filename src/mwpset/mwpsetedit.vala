/*
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 * (c) Jonathan Hudson <jh+mwptools@daria.co.uk>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

namespace Mwpset {
	const int RROW=3;
	const int VROW=4;
	[GtkTemplate (ui = "/org/stronnag/mwp/mwpsetedit.ui")]
	public class EditWindow : Adw.Window {
		[GtkChild]
		private unowned Gtk.Grid setgrid;
		[GtkChild]
		private unowned Gtk.Label sumtext;
		[GtkChild]
		private unowned	Gtk.Label deftext;
		[GtkChild]
		private unowned Gtk.Button usedef;
		[GtkChild]
		private unowned	Gtk.Button appset;

		public signal void changed(string s);

		private Mwpset.Window _pw;

		public EditWindow(Mwpset.Window pw) {
			_pw = pw;
			transient_for = pw;
			this.default_width = pw.default_width -  80;
		}

		public void run(XReader.KeyEntry k) {
			Gtk.TextView desctext = new Gtk.TextView();
			bool have_range = false;
			title = k.name;
			sumtext.label = k.summary;
			var dtxt = k.description;

			Gtk.TextIter ti={};
			desctext.buffer.get_start_iter(out ti);
			desctext.wrap_mode = Gtk.WrapMode.WORD;
			desctext.set_editable (false);
			desctext.hexpand = true;
			desctext.set_cursor_visible(false);
			desctext.buffer.insert_markup(ref ti, dtxt, -1);
			int width = 1 + (int)(k.feature&(XReader.Special.FONT|XReader.Special.COLOUR)); // just happens to do the right thing.
			setgrid.attach(desctext, 1,1,width);

			var dv = XReader.normalise(k._default);
			deftext.label = dv;

			if(k._enum != null) {
				int i = 0;
				int j = 0;
				var rs = k.value.get_string();
				string []evstrs = {};
				foreach (var ei in k._enum.eset.data) {
					if (ei.k == rs) {
						j = i;
					}
					evstrs += ei.k;
					i++;
				}
				var dd =  new Gtk.DropDown.from_strings(evstrs);
				dd.selected = j;
				setgrid.attach (dd, 1, VROW);

			} else if (k.choices != null) {
				var dd =  new Gtk.DropDown.from_strings(k.choices.data);
				int i = 0;
				int j = 0;
				var rs = k.value.print(false);

				foreach (var ci  in k.choices.data) {
					if (ci == rs[1:rs.length-1]) { // remove quotes
						i = j;
					}
					j++;
				}
				dd.selected = i;
				setgrid.attach (dd, 1, VROW);
			} else {
				var rs = XReader.format_variant(k);
				if(k.feature == 0) {
					var o = new Gtk.Entry();
					o.buffer.set_text(rs.data);
					setgrid.attach (o, 1, VROW);
					o.activate.connect(() => {
							if(have_range) {
								check_range(k, o);
							}
						});
				} else {
					int ns = 1;
					var parts = rs.split("/");
					if((k.feature & XReader.Special.FONT) != 0) {
						var fd = new Gtk.FontDialog();
						fd.language = Pango.Language.from_string("en");
						var fdb = new Gtk.FontDialogButton(fd);
						fdb.font_desc = Pango.FontDescription.from_string (parts[0]);
						setgrid.attach (fdb, ns, VROW);
						ns++;
					}

					if((k.feature & XReader.Special.COLOUR) != 0) {
						var cdl = new Gtk.ColorDialog();
						cdl.set_with_alpha(true);
						Gtk.ColorDialogButton button = new Gtk.ColorDialogButton (cdl);
						Gdk.RGBA rgba = Gdk.RGBA ();
                                                var np = parts.length;
                                                bool tmp = false;
                                                if(np > 0) {
                                                    np--;
                                                    tmp = rgba.parse (parts[np]);
                                                }
						if (!tmp) {
							rgba = {0.0f,0.0f,0.0f,0.0f};
						}
						button.rgba = rgba;
						var cl = new Gtk.Label(to_hexcol(rgba));
						setgrid.attach (button, ns, VROW);
						setgrid.attach (cl, ns+1, VROW);
						button.notify["rgba"].connect(() => {
								Gdk.RGBA b = button.get_rgba();
								cl.label = to_hexcol(b);
							});
					}
				}
			}

			StringBuilder sb = new StringBuilder("");
			if(k.min != null) {
				sb.append_printf("Minimum: %s ", k.min);
			}
			if(k.max != null) {
				sb.append_printf("Maximum: %s ", k.max);
			}
			if(sb.str.length > 0) {
				have_range = true;
				var l1 = new Gtk.Label(sb.str);
				l1.xalign = 0;
				setgrid.attach (l1, 1, RROW);
				var l0 = new Gtk.Label("<b>Range:</b>");
				l0.use_markup = true;
				l0.xalign = 0;
				setgrid.attach (l0, 0, RROW);
			} else if(k.type == "as") {
				var l0 = new Gtk.Label("<b>Array format:</b>");
				l0.use_markup = true;
				l0.xalign = 0;
				setgrid.attach (l0, 0, RROW);
				var tav = new Gtk.TextView();
				Gtk.TextIter tai={};
				tav.buffer.get_start_iter(out tai);
				tav.wrap_mode = Gtk.WrapMode.WORD;
				tav.set_editable (false);
				tav.hexpand = true;
				tav.set_cursor_visible(false);
				var tavtxt = "<b><tt>['item1','item2','itemN']</tt></b>. Brackets, commas, quotes are required. <b><tt>[]</tt></b> denotes empty array";
				tav.buffer.insert_markup(ref tai, tavtxt, -1);
				setgrid.attach (tav, 1, RROW);
			}

			// Apply
			appset.clicked.connect(() => {
					if(k._enum != null || k.choices != null) {
						var dd = setgrid.get_child_at(1, VROW) as Gtk.DropDown;
						var i = dd.selected;
						var c = ((Gtk.StringList)dd.model).get_string(i);
						//var rs = k.value.get_string();
						string rs = XReader.format_variant(k);
						if(rs != c) {
							changed(c);
						};
						close();
					} else {
						bool ok = true;
						string str = null;
						if(k.feature ==  0) {
							var o = setgrid.get_child_at(1, VROW) as Gtk.Entry;
							if(have_range) {
								ok = check_range(k, o);
							}
							str = o.text;
						} else {
							int ns = 1;
							if((k.feature & XReader.Special.FONT) != 0) {
								var o = setgrid.get_child_at(ns, VROW) as Gtk.FontDialogButton;
								str = o.font_desc.to_string();
								ns += 1;
							}
							if((k.feature & XReader.Special.COLOUR) != 0) {
								var o = setgrid.get_child_at(ns, VROW) as Gtk.ColorDialogButton;
								Gdk.RGBA b = o.get_rgba();
								var cstr = to_hexcol(b);
								var cl = setgrid.get_child_at(ns+1, VROW) as Gtk.Label;
								cl.label = cstr;
								if (str == null) {
									str = cstr;
								} else {
									str = "%s/%s".printf(str, cstr);
								}
							}
						}
							if (ok) {
							string rs = XReader.format_variant(k);
							if(str != rs) {
								changed(str);
							};
							close();
						}
					}
				});


			// Use default
			usedef.clicked.connect(() => {
					if(k._enum != null) {
						var dd = setgrid.get_child_at(1, VROW) as Gtk.DropDown;
						int i = 0;
						int j = 0;
						var kdv = XReader.normalise(k._default); // FIXME
						foreach (var ei in k._enum.eset.data) {
							if (ei.k == kdv) {
								i = j;
								break;
							}
							j++;
						}
						dd.selected = i;
					} else if (k.choices != null) {
						var dd = setgrid.get_child_at(1, VROW) as Gtk.DropDown;
						int i = 0;
						int j = 0;
						var s = XReader.normalise(k._default);
						foreach (var ci  in k.choices.data) {
							if (ci == s) {
								i = j;
							}
							j++;
						}
						dd.selected = i;
					} else {
						if(k.feature == 0) {
							var o = setgrid.get_child_at(1, VROW) as Gtk.Entry;
							var s = XReader.normalise(k._default);
							o.buffer.set_text(s.data);
						} else {
							int ns = 1;
							var s = XReader.normalise(k._default);
							var parts = s.split("/");
							if((k.feature & XReader.Special.FONT) != 0) {
								var o = setgrid.get_child_at(ns, VROW) as Gtk.FontDialogButton;
								o.font_desc = Pango.FontDescription.from_string (parts[0]);
								ns += 1;
							}

							if ((k.feature & XReader.Special.COLOUR) != 0) {
								Gdk.RGBA rgba = Gdk.RGBA ();
								var np = parts.length-1;
                                                                bool tmp = false;
                                                                if(np > 0) {
                                                                    np--;
                                                                    tmp = rgba.parse (parts[np]);
                                                                }
                                                                if (!tmp) {
                                                                    rgba = {0.0f,0.0f,0.0f,0.0f};
                                                                }
								var o = setgrid.get_child_at(ns, VROW) as Gtk.ColorDialogButton;
								o.set_rgba(rgba);
								var str = to_hexcol(rgba);
								var cl = setgrid.get_child_at(ns+1, VROW) as Gtk.Label;
								cl.label = str;
							}
						}
					}
				});
			present();
		}

		bool check_range(XReader.KeyEntry k, Gtk.Entry e) {
			bool ok = true;
			var ival = int.parse(e.text);
			if(k.min != null) {
				var mval = int.parse(k.min);
				if(ival < mval) {
					e.text = XReader.format_variant(k);
					ok = false;
				}
			}
			if(ok && k.max != null) {
				var mval = int.parse(k.max);
				if(ival > mval) {
					e.text = XReader.format_variant(k);
					ok = false;
				}
			}
			if(!ok) {
				_pw.add_toast_text("Value %d is out of range".printf(ival));
			}
			return ok;
		}

		string to_hexcol(Gdk.RGBA c) {
			var sb = new StringBuilder("#");
			sb.append_printf("%02x%02x%02x", (uint8)(c.red*255.0f), (uint8)(c.green*255.0f), (uint8)(c.blue*255.0f));
			uint8 ualfa = (uint8)(c.alpha*255.0f);
			if(ualfa != 0xff) {
				sb.append_printf("%02x", ualfa);
			}
			return sb.str;
		}
	}
}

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

namespace Mwp {
	public class SerialWatcher : Object {
		public SerialWatcher() {}
		public void run() {
			Timeout.add(2000, () => {
					var devs = MwpMisc.check_ports();
					if (devs != null) {
						foreach (var sptr in devs) {
							if (Mwp.find_combo(Mwp.dev_combox, sptr) == -1) {
								var addme = MwpMisc.check_insert_name(sptr);
								if (addme == 1) {
									Mwp.prepend_combo(Mwp.dev_combox, sptr);
								} else if (addme == -1) {
									Mwp.append_combo(Mwp.dev_combox, sptr);
								}
							}
						}
					}
					var snames = Mwp.list_combo(Mwp.dev_combox);
					foreach (var name in snames) {
						if(MwpMisc.check_delete_name((char*)name.data) == 0) {
							var found = false;
							if (devs != null) {
								foreach  (var sptr in devs) {
									if(sptr == name) {
										found = true;
										break;
									}
								}
							}
							if (!found) {
								Mwp.remove_combo(Mwp.dev_combox, name);
							}
						}
					}
					return true;
				});
		}
	}
}

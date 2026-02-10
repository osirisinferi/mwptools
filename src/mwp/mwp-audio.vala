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

namespace Audio {
	public class Player {
		public void play(string filename) {
			var pipeline = Gst.ElementFactory.make ("playbin", "player");
			var bus = pipeline.get_bus ();
			bus.add_watch (0, (b, message) => {
					switch (message.type) {
					case Gst.MessageType.ERROR:
					case Gst.MessageType.EOS:
					pipeline.set_state (Gst.State.NULL);
					b.remove_watch();
					pipeline = null;
					bus = null;
					return false;
					default:
					break;
					}
					return true;
				});
			try {
				var uri = Gst.filename_to_uri(filename);
				pipeline.set("uri", uri);
				pipeline.set_state(Gst.State.PLAYING);
			} catch {
				MWPLog.message("Audio: Failed to open %s\n", filename);
			}
		}
	}

	uint spktid = 0;
	void play_alarm_sound(string sfn) {
		if(Mwp.conf.beep && Mwp.replayer != Mwp.Player.SQL) {
			var fn = MWPUtils.find_conf_file(sfn);
            if(fn != null) {
				var p = new Audio.Player();
				p.play(fn);
			}
		}
	}

	private void start_audio(bool live = true) {
		if (spktid == 0) {
            if(Mwp.window.audio_cb.active) {
                string voice = null;
                switch(Mwp.spapi) {
				case 1:
					voice = Mwp.conf.evoice;
					if (voice == "default")
						voice = "en"; // thanks, espeak-ng
					break;
				case 2:
					voice = Mwp.conf.svoice;
					break;
				case 3:
					voice = Mwp.conf.fvoice;
					break;
				default:
					voice = null;
					break;
                }
            }
        }
    }
}

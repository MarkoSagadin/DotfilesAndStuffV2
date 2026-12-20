#!/usr/bin/env python3
import gi

gi.require_version("Playerctl", "2.0")
from gi.repository import Playerctl, GLib, Gio
from gi.repository.Playerctl import Player
import argparse
import logging
import sys
import signal
import json
import os
from typing import List

logger = logging.getLogger(__name__)


def signal_handler(sig, frame):
    logger.info("Received signal to stop, exiting")
    sys.stdout.write("\n")
    sys.stdout.flush()
    # loop.quit()
    sys.exit(0)


class PlayerManager:
    def __init__(self, selected_player=None, excluded_player=[], status=False):
        self.manager = Playerctl.PlayerManager()
        self.loop = GLib.MainLoop()
        self.only_status = status
        self.manager.connect(
            "name-appeared", lambda *args: self.on_player_appeared(*args)
        )
        self.manager.connect(
            "player-vanished", lambda *args: self.on_player_vanished(*args)
        )

        signal.signal(signal.SIGINT, signal_handler)
        signal.signal(signal.SIGTERM, signal_handler)
        signal.signal(signal.SIGPIPE, signal.SIG_DFL)
        self.selected_player = selected_player
        self.excluded_player = excluded_player.split(",") if excluded_player else []

        self.init_players()

    def init_players(self):
        for player in self.manager.props.player_names:
            if player.name in self.excluded_player:
                continue
            if self.selected_player is not None and self.selected_player != player.name:
                logger.debug(f"{player.name} is not the filtered player, skipping it")
                continue
            self.init_player(player)

    def run(self):
        logger.info("Starting main loop")
        self.loop.run()

    @staticmethod
    def player_ready(player_name):
        """True when the player answers on D-Bus.

        A starting app (e.g. Spotify) claims its D-Bus name before its player
        interface answers. Handing such a player to playerctl makes libplayerctl
        abort the whole script (a fatal "could not get metadata" error that
        Python can't catch), which left the waybar module empty."""
        try:
            Gio.bus_get_sync(Gio.BusType.SESSION).call_sync(
                "org.mpris.MediaPlayer2." + player_name.instance,
                "/org/mpris/MediaPlayer2",
                "org.freedesktop.DBus.Properties",
                "Get",
                GLib.Variant("(ss)", ("org.mpris.MediaPlayer2.Player", "Metadata")),
                None,
                Gio.DBusCallFlags.NONE,
                1000,
                None,
            )
            return True
        except GLib.Error as e:
            logger.info(f"{player_name.name} not ready: {e.message}")
            return False

    def init_player(self, player_name, attempt=1):
        logger.info(f"Initialize new player: {player_name.name} (attempt {attempt})")
        if not self.player_ready(player_name):
            if attempt < 30:
                GLib.timeout_add_seconds(1, self.retry_init_player, player_name, attempt + 1)
            else:
                logger.warning(f"Giving up on {player_name.name}, it never answered")
            return
        try:
            player = Playerctl.Player.new_from_name(player_name)
            player.connect("playback-status", self.on_playback_status_changed, None)
            player.connect("metadata", self.on_metadata_changed, None)
            self.manager.manage_player(player)
        except GLib.Error as e:
            logger.warning(f"Could not watch {player_name.name}: {e.message}")
            return
        self.on_metadata_changed(player, player.props.metadata)
        # Some players publish the track a moment after appearing: look again
        GLib.timeout_add_seconds(2, self.refresh_output)

    def retry_init_player(self, player_name, attempt):
        self.init_player(player_name, attempt)
        return False  # run once

    def refresh_output(self):
        self.show_most_important_player()
        return False  # run once

    def get_players(self) -> List[Player]:
        return self.manager.props.players

    def write_output(self, text, player):
        logger.debug(f"Writing output: {text}")

        output = {
            "text": text,
            "class": "custom-" + player.props.player_name,
            "alt": player.props.player_name,
        }

        sys.stdout.write(json.dumps(output) + "\n")
        sys.stdout.flush()

    def clear_output(self):
        sys.stdout.write("\n")
        sys.stdout.flush()

    def on_playback_status_changed(self, player, status, _=None):
        logger.debug(
            f"Playback status changed for player {player.props.player_name}: {status}"
        )
        self.on_metadata_changed(player, player.props.metadata)

    def get_first_playing_player(self):
        players = self.get_players()
        logger.debug(f"Getting first playing player from {len(players)} players")
        if len(players) > 0:
            # if any are playing, show the first one that is playing
            # reverse order, so that the most recently added ones are preferred
            for player in players[::-1]:
                if player.props.status == "Playing":
                    return player
            # if none are playing, show the first one
            return players[0]
        else:
            logger.debug("No players found")
            return None

    def show_most_important_player(self):
        logger.debug("Showing most important player")
        # show the currently playing player
        # or else show the first paused player
        # or else show nothing
        current_player = self.get_first_playing_player()
        if current_player is not None:
            self.on_metadata_changed(current_player, current_player.props.metadata)
        else:
            self.clear_output()

    def on_metadata_changed(self, player, metadata, _=None):
        logger.debug(f"Metadata changed for player {player.props.player_name}")
        player_name = player.props.player_name
        artist = player.get_artist()
        # "or": some players report no title; waybar's "escape": true already escapes &
        title = player.get_title() or ""

        track_info = ""
        if (
            player_name == "spotify"
            and "mpris:trackid" in metadata.keys()
            and ":ad:" in player.props.metadata["mpris:trackid"]
        ):
            track_info = "Advertisement"
        elif artist is not None and title is not None:
            track_info = f"{artist} - {title}"
        else:
            track_info = title

        if track_info and self.only_status:
            if player.props.status == "Playing":
                msg = "Playing"
            else:
                msg = "Paused"

            output = {
                "alt": msg,
            }

            sys.stdout.write(json.dumps(output) + "\n")
            sys.stdout.flush()

            return

        # only print output if no other player is playing
        current_playing = self.get_first_playing_player()
        if (
            current_playing is None
            or current_playing.props.player_name == player.props.player_name
        ):
            self.write_output(track_info, player)
        else:
            logger.debug(
                f"Other player {current_playing.props.player_name} is playing, skipping"
            )

    def on_player_appeared(self, _, player):
        logger.info(f"Player has appeared: {player.name}")
        if player.name in self.excluded_player:
            logger.debug(
                "New player appeared, but it's in exclude player list, skipping"
            )
            return
        if player is not None and (
            self.selected_player is None or player.name == self.selected_player
        ):
            self.init_player(player)
        else:
            logger.debug(
                "New player appeared, but it's not the selected player, skipping"
            )

    def on_player_vanished(self, _, player):
        logger.info(f"Player {player.props.player_name} has vanished")
        self.show_most_important_player()


def parse_arguments():
    parser = argparse.ArgumentParser()

    # Only output the play status
    parser.add_argument("-s", "--status", action="store_true")

    # Increase verbosity with every occurrence of -v
    parser.add_argument("-v", "--verbose", action="count", default=0)

    parser.add_argument("-x", "--exclude", help="Comma-separated list of excluded players")

    # Define for which player we"re listening
    parser.add_argument("--player")

    parser.add_argument("--enable-logging", action="store_true")

    return parser.parse_args()


def main():
    arguments = parse_arguments()

    # Initialize logging
    if arguments.enable_logging:
        logfile = os.path.join(
            os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "waybar-mediaplayer.log"
        )
        logging.basicConfig(
            filename=logfile,
            level=logging.DEBUG,
            format="%(asctime)s %(name)s %(levelname)s:%(lineno)d %(message)s",
        )

    # Logging is set by default to WARN and higher.
    # With every occurrence of -v it's lowered by one
    logger.setLevel(max((3 - arguments.verbose) * 10, 0))

    logger.info("Creating player manager")
    if arguments.player:
        logger.info(f"Filtering for player: {arguments.player}")
    if arguments.exclude:
        logger.info(f"Exclude player {arguments.exclude}")

    player = PlayerManager(arguments.player, arguments.exclude, arguments.status)
    player.run()


if __name__ == "__main__":
    main()

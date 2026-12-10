import haxe.Json;
import js.Browser;
import js.lib.Promise;
import js.html.Element;
import shunt.track.Track;
import view.Paint;

/**
 * Starts the game once the page is ready: waits for the fonts (the car
 * numbers are painted in them), loads every track in the list the checks
 * read too (`tracks/index.json`), and hands them to `Game`.
 */
class Main {
	static inline final trackFolder = "tracks/";

	static function main() {
		if (!canDraw3D()) return sayItCantDraw3D();
		givePagePlayerColour();
		Browser.document.fonts.ready.then(_ -> textOf("index.json"))
			.then(list -> Promise.all([for (file in (Json.parse(list) : Array<String>)) textOf(file)]))
			.then(files -> new Game([for (file in files) Track.fromJson(file)], pageParts()));
	}

	/**
	 * Whether this browser can draw in 3D (WebGL). Some can't, or have it
	 * turned off (after the graphics card's driver crashed, say): without it
	 * the game stopped before drawing anything, on a blank page (Tom, 10 Dec).
	 */
	static function canDraw3D():Bool {
		var canvas = Browser.document.createCanvasElement();
		return canvas.getContext("webgl2") != null || canvas.getContext("webgl") != null;
	}

	/** Instead of the game: what went wrong, and what to try. */
	static function sayItCantDraw3D() {
		var note = Browser.document.createDivElement();
		note.className = "no-3d";
		note.innerHTML = '<h1>${hud.Words.no3DTitle}</h1><p>${hud.Words.no3DHelp}</p>';
		Browser.document.body.appendChild(note);
	}

	/** The text of a file in the tracks folder. */
	static function textOf(file:String):Promise<String> {
		return Browser.window.fetch(trackFolder + file).then(response -> response.text());
	}

	/** The page's stylesheet takes the player's colour from the same place the 3D car does. */
	static function givePagePlayerColour() {
		Browser.document.documentElement.style.setProperty("--player", Paint.css(Paint.liveries[0].colour));
	}

	static function pageParts():Game.PageParts {
		return {
			stage: part("stage"),
			hud: part("hud"),
			panels: part("panels"),
			brakePad: part("brake-pad"),
			pauseButton: part("pause-button")
		};
	}

	static function part(id:String):Element {
		return Browser.document.getElementById(id);
	}
}

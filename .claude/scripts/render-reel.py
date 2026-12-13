"""Render the RhoGAM Boy showreel artifact to mp4 (video + synthesized soundtrack).

The reel page exposes window.__reel (setup/frame/audio) for deterministic
offline capture. Frames come from a Playwright element screenshot of #stage,
so the GSAP-animated DOM text is captured along with the canvas graphics;
the soundtrack is re-rendered through an OfflineAudioContext.

  REEL_DIR=<folder with index.html+mother.png> python render-reel.py stills 2.8,5.3,13
  REEL_DIR=<folder> PACE=29 HEAD=1 COVER=3.7 python render-reel.py video out.mp4

HEAD holds the frame at second COVER as a still cover at the head of the
video (audio is delayed to match), so the first frame is a composed image
rather than the blank start of the entrance animation. Use the same COVER
second for the page's poster image. PACE sets the reel's own length, so
PACE + HEAD is the length of the finished file.
"""
import sys, os, base64, subprocess, threading, http.server, functools
from playwright.sync_api import sync_playwright
import imageio_ffmpeg

HERE = os.path.abspath(os.environ['REEL_DIR'])
MODE = sys.argv[1] if len(sys.argv) > 1 else 'stills'
OUT  = sys.argv[2] if len(sys.argv) > 2 else os.path.join(HERE, 'out.mp4')
FPS   = 30
HEAD  = float(os.environ.get('HEAD', '0'))    # seconds of cover hold at the head
COVER = float(os.environ.get('COVER', '0'))   # second of the reel to hold as cover
PACE  = float(os.environ.get('PACE', '0'))    # reel length in seconds; 0 keeps the page default
FF    = imageio_ffmpeg.get_ffmpeg_exe()

srv = http.server.ThreadingHTTPServer(('127.0.0.1', 0),
        functools.partial(http.server.SimpleHTTPRequestHandler, directory=HERE))
srv.RequestHandlerClass.log_message = lambda *a: None
threading.Thread(target=srv.serve_forever, daemon=True).start()
url = f'http://127.0.0.1:{srv.server_port}/index.html'

with sync_playwright() as p:
    b  = p.chromium.launch(channel='chrome', args=['--force-device-scale-factor=1'])
    pg = b.new_page(viewport={'width': 1920, 'height': 1080}, device_scale_factor=1)
    errs = []
    pg.on('pageerror', lambda e: errs.append(str(e)))
    pg.goto(url, wait_until='networkidle')
    pg.wait_for_function('window.__reel', timeout=30000)
    pg.evaluate('document.fonts.ready')
    info = pg.evaluate('window.__reel.setup()')
    if PACE:
        pg.evaluate('len=>window.__reel.pace(len)', PACE)
    dur  = pg.evaluate('window.__reel.RT(window.__reel.DUR)')
    print('stage/canvas', info, 'seconds', round(dur, 2), 'errors', errs, flush=True)
    stage = pg.locator('#stage')
    shot  = lambda: stage.screenshot(type='jpeg', quality=94)
    seek  = lambda t: pg.evaluate('t=>window.__reel.frame(t*window.__reel.SPD)', t)

    if MODE == 'stills':
        ts = [float(x) for x in sys.argv[2].split(',')] if len(sys.argv) > 2 else [1, 5, 9, 13, 17, 21, 25, 29]
        d = os.path.join(HERE, 'stills'); os.makedirs(d, exist_ok=True)
        for t in ts:
            seek(t)
            open(os.path.join(d, f'{t:05.2f}.jpg'), 'wb').write(shot())
        print('stills ->', d, 'errors', errs)
    else:
        wav = os.path.join(HERE, 'reel.wav')
        raw = os.path.join(HERE, 'reel-raw.wav')
        open(raw, 'wb').write(base64.b64decode(pg.evaluate('window.__reel.audio()')))
        af = 'loudnorm=I=-16:TP=-1.5:LRA=11'
        if HEAD:
            af += f',adelay={int(HEAD*1000)}|{int(HEAD*1000)}'
        subprocess.run([FF, '-y', '-loglevel', 'error', '-i', raw,
                        '-af', af, '-ar', '44100', wav], check=True)
        n = int(round(dur * FPS))
        proc = subprocess.Popen([FF, '-y', '-loglevel', 'error',
            '-f', 'image2pipe', '-framerate', str(FPS), '-c:v', 'mjpeg', '-i', '-', '-i', wav,
            '-c:v', 'libx264', '-preset', 'medium', '-crf', '20',
            '-vf', 'scale=in_range=pc:out_range=tv:out_color_matrix=bt709,format=yuv420p',
            '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-color_range', 'tv',
            '-c:a', 'aac', '-b:a', '192k', '-shortest', '-movflags', '+faststart', OUT], stdin=subprocess.PIPE)
        if HEAD:
            seek(COVER)
            cover = shot()
            for _ in range(int(round(HEAD * FPS))):
                proc.stdin.write(cover)
        for i in range(n):
            seek(i / FPS)
            proc.stdin.write(shot())
            if i % 150 == 0: print(f'  {i}/{n}', flush=True)
        proc.stdin.close(); proc.wait()
        print('frames', n + int(round(HEAD * FPS)), 'head', HEAD, 'errors', errs, '->', OUT)
    b.close()
srv.shutdown()

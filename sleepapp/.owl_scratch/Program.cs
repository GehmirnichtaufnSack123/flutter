using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;

namespace OwlPreview
{
    static class Program
    {
        static readonly string[] Moods = { "calm", "curious", "thinking", "encouraging", "pleased", "comforting" };

        static void Cell(Graphics g, Palette p, Look look, double blink, double breath, double open, int x, int y, int size)
        {
            var canvas = new Canvas(g);
            canvas.Save();
            canvas.Translate(x, y);
            canvas.ClipRect(0, 0, size, size);
            OwlPainter.Draw(canvas, size, size, new OwlColors(p), look, blink, breath, open);
            canvas.Restore();
        }

        static Bitmap Render(Palette p, int cols, int rows, int size, int ss, Action<Graphics, int> draw)
        {
            return RenderPx(p, cols * size, rows * size, ss, draw);
        }

        static Bitmap RenderPx(Palette p, int wPx, int hPx, int ss, Action<Graphics, int> draw)
        {
            var bmp = new Bitmap(wPx * ss, hPx * ss);
            using (var g = Graphics.FromImage(bmp))
            {
                g.Clear(p.Background);
                g.ScaleTransform(ss, ss);
                draw(g, ss);
            }
            return bmp;
        }

        static Bitmap Down(Bitmap src, int ss)
        {
            var dst = new Bitmap(src.Width / ss, src.Height / ss);
            using (var g = Graphics.FromImage(dst))
            {
                g.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic;
                g.PixelOffsetMode = System.Drawing.Drawing2D.PixelOffsetMode.HighQuality;
                g.DrawImage(src, new Rectangle(0, 0, dst.Width, dst.Height), new Rectangle(0, 0, src.Width, src.Height), GraphicsUnit.Pixel);
            }
            return dst;
        }

        static Look Sym(EyeLook e, double tilt = 0, double blush = 0, double beak = 1)
        {
            return new Look { Left = EyeLook.Lerp(e, e, 0), Right = EyeLook.Lerp(e, e, 0), Tilt = tilt * Math.PI / 180, Blush = blush, BeakScale = beak };
        }

        static Look[][] Variants()
        {
            return new Look[][]
            {
                new Look[]
                {
                    Sym(new EyeLook { UpperY = -1.3, LowerY = 0.8, LowerBulge = -0.35, PupilSize = 0.6, BrowLift = 0.85, BrowArch = 0.42, Shine = 1.25 }, 0, 0.3),
                    Sym(new EyeLook { UpperY = -0.95, UpperBulge = -0.3, LowerY = 0.85, LowerBulge = -0.55, PupilSize = 0.6, BrowLift = 0.85, BrowArch = 0.42, Shine = 1.25 }, 0, 0.3),
                    Sym(new EyeLook { UpperY = -1.3, LowerY = 0.8, LowerBulge = -0.35, PupilSize = 0.66, BrowLift = 0.85, BrowArch = 0.42, Shine = 1.4 }, 0, 0.3),
                    Sym(new EyeLook { Size = 1.08, UpperY = -1.3, LowerY = 1.3, PupilSize = 0.62, PupilY = -0.06, BrowLift = 1.0, BrowArch = 0.5, Shine = 1.25 }, 0, 0.3),
                    Sym(new EyeLook { UpperY = -1.1, UpperBulge = -0.45, LowerY = 0.75, LowerBulge = -0.5, PupilSize = 0.62, PupilY = 0, BrowLift = 0.9, BrowArch = 0.45, Shine = 1.3 }, 0, 0.3),
                    Sym(new EyeLook { UpperY = -1.3, LowerY = 0.8, LowerBulge = -0.35, PupilSize = 0.62, PupilY = -0.1, BrowLift = 0.85, BrowArch = 0.42, Shine = 1.25 }, 0, 0.3, 1.08)
                },
                new Look[]
                {
                    Sym(new EyeLook { UpperY = -1.3, LowerY = 1.3, PupilSize = 0.72, PupilY = 0.04, BrowLift = 0.2, BrowTilt = 1.0, BrowArch = 0.18, Shine = 1.4 }, -4, 0.25),
                    Sym(new EyeLook { UpperY = -1.1, LowerY = 1.1, LowerBulge = -0.3, PupilSize = 0.7, PupilY = 0.04, BrowLift = 0.2, BrowTilt = 1.0, BrowArch = 0.18, Shine = 1.4 }, -4, 0.25),
                    Sym(new EyeLook { UpperY = -1.3, LowerY = 1.3, PupilSize = 0.74, PupilY = 0.08, BrowLift = 0.1, BrowTilt = 1.0, BrowArch = 0.2, Shine = 1.5 }, -5, 0.25),
                    Sym(new EyeLook { UpperY = -1.3, LowerY = 1.3, PupilSize = 0.72, PupilY = 0.04, BrowLift = 0.0, BrowTilt = 1.2, BrowArch = 0.12, Shine = 1.4 }, -4, 0.25),
                    Sym(new EyeLook { Size = 0.94, UpperY = -1.3, LowerY = 1.3, PupilSize = 0.74, PupilY = 0.06, BrowLift = 0.1, BrowTilt = 1.0, BrowArch = 0.18, Shine = 1.5 }, -4, 0.25),
                    Sym(new EyeLook { UpperY = -1.3, LowerY = 1.3, PupilSize = 0.72, PupilY = 0.04, BrowLift = 0.2, BrowTilt = 1.0, BrowArch = 0.18, Shine = 1.4 }, -4, 0.25, 0.92)
                },
                new Look[]
                {
                    Sym(new EyeLook { UpperY = -0.1, UpperBulge = -1.1, LowerY = -0.1, LowerBulge = -1.1, CloseY = -0.1, CloseBulge = -1.1, BrowLift = 0.9, BrowArch = 0.38 }, 0, 0.5),
                    Sym(new EyeLook { UpperY = -0.05, UpperBulge = -1.3, LowerY = -0.05, LowerBulge = -1.3, CloseY = -0.05, CloseBulge = -1.3, BrowLift = 0.9, BrowArch = 0.38 }, 0, 0.5),
                    Sym(new EyeLook { Size = 1.1, UpperY = -0.1, UpperBulge = -1.1, LowerY = -0.1, LowerBulge = -1.1, CloseY = -0.1, CloseBulge = -1.1, BrowLift = 1.2, BrowArch = 0.45 }, 0, 0.5, 1.1),
                    Look.Of("calm"),
                    Look.Of("curious"),
                    Look.Of("thinking")
                }
            };
        }

        static void Main(string[] args)
        {
            string outDir = args.Length > 0 ? args[0] : ".";
            Directory.CreateDirectory(outDir);
            int ss = 3;
            int size = 300;

            foreach (var dark in new[] { false, true })
            {
                var p = dark ? Palette.Dark : Palette.Light;
                string tag = dark ? "dark" : "light";

                var vars = Variants();
                int vs = 200, vh = 135;
                using (var big = RenderPx(p, 6 * vs, 3 * vh, ss, (g, k) =>
                {
                    for (int r = 0; r < vars.Length; r++)
                        for (int i = 0; i < vars[r].Length; i++)
                        {
                            var canvas = new Canvas(g);
                            canvas.Save();
                            canvas.Translate(i * vs, r * vh);
                            canvas.ClipRect(0, 0, vs, vh);
                            canvas.Translate(0, -vs * 0.03);
                            OwlPainter.Draw(canvas, vs, vs, new OwlColors(p), vars[r][i], 0, 0, 0);
                            canvas.Restore();
                        }
                }))
                using (var small = Down(big, ss))
                    small.Save(System.IO.Path.Combine(outDir, "variants_" + tag + ".png"), ImageFormat.Png);

                using (var big = Render(p, 3, 2, size, ss, (g, k) =>
                {
                    for (int i = 0; i < Moods.Length; i++)
                        Cell(g, p, Look.Of(Moods[i]), 0, 0, 0, (i % 3) * size, (i / 3) * size, size);
                }))
                using (var small = Down(big, ss))
                    small.Save(System.IO.Path.Combine(outDir, "moods_" + tag + ".png"), ImageFormat.Png);

                using (var big = Render(p, 6, 2, size / 2, ss, (g, k) =>
                {
                    int cs = size / 2;
                    for (int i = 0; i < Moods.Length; i++)
                    {
                        Cell(g, p, Look.Of(Moods[i]), 0.5, 0, 0, i * cs, 0, cs);
                        Cell(g, p, Look.Of(Moods[i]), 1.0, 0, 1.0, i * cs, cs, cs);
                    }
                }))
                using (var small = Down(big, ss))
                    small.Save(System.IO.Path.Combine(outDir, "states_" + tag + ".png"), ImageFormat.Png);

                using (var big = Render(p, 8, 1, 120, ss, (g, k) =>
                {
                    int x = 0;
                    for (int i = 0; i < Moods.Length; i++)
                    {
                        Cell(g, p, Look.Of(Moods[i]), 0, 0, 0, x, 0, 120);
                        x += 120;
                    }
                    Cell(g, p, Look.Of("calm"), 0, 0, 0, x, 28, 64);
                    Cell(g, p, Look.Of("pleased"), 0, 0, 0, x + 64, 28, 64);
                }))
                using (var small = Down(big, ss))
                    small.Save(System.IO.Path.Combine(outDir, "small_" + tag + ".png"), ImageFormat.Png);

                using (var big = Render(p, 6, 1, size / 2, ss, (g, k) =>
                {
                    int cs = size / 2;
                    var from = Look.Of("calm");
                    var to = Look.Of("encouraging");
                    double[] ts = { 0, 0.25, 0.5, 0.75, 1.0, 0 };
                    for (int i = 0; i < 5; i++)
                        Cell(g, p, Look.Lerp(from, to, ts[i]), 0, 0, 0, i * cs, 0, cs);
                    Cell(g, p, Look.Of("curious"), 0, 0.5, 0.5, 5 * cs, 0, cs);
                }))
                using (var small = Down(big, ss))
                    small.Save(System.IO.Path.Combine(outDir, "transition_" + tag + ".png"), ImageFormat.Png);

                int hs = 400, hh = 250;
                using (var big = RenderPx(p, 3 * hs, 2 * hh, ss, (g, k) =>
                {
                    for (int i = 0; i < Moods.Length; i++)
                    {
                        var canvas = new Canvas(g);
                        canvas.Save();
                        canvas.Translate((i % 3) * hs, (i / 3) * hh);
                        canvas.ClipRect(0, 0, hs, hh);
                        canvas.Translate(0, -hs * 0.02);
                        OwlPainter.Draw(canvas, hs, hs, new OwlColors(p), Look.Of(Moods[i]), 0, 0, i == 0 ? 0.0 : 0.0);
                        canvas.Restore();
                    }
                }))
                using (var small = Down(big, ss))
                    small.Save(System.IO.Path.Combine(outDir, "heads_" + tag + ".png"), ImageFormat.Png);

                string[] beakMoods = { "calm", "encouraging" };
                double[] opens = { 0, 0.5, 1.0 };
                using (var big = RenderPx(p, 3 * hs, 2 * hh, ss, (g, k) =>
                {
                    for (int r = 0; r < 2; r++)
                        for (int i = 0; i < 3; i++)
                        {
                            var canvas = new Canvas(g);
                            canvas.Save();
                            canvas.Translate(i * hs, r * hh);
                            canvas.ClipRect(0, 0, hs, hh);
                            canvas.Translate(0, -hs * 0.02);
                            OwlPainter.Draw(canvas, hs, hs, new OwlColors(p), Look.Of(beakMoods[r]), 0, 0, opens[i]);
                            canvas.Restore();
                        }
                }))
                using (var small = Down(big, ss))
                    small.Save(System.IO.Path.Combine(outDir, "beak_" + tag + ".png"), ImageFormat.Png);
            }
            Console.WriteLine("done");
        }
    }
}

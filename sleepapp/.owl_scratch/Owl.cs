using System;
using System.Collections.Generic;
using System.Drawing;

namespace OwlPreview
{
    class EyeLook
    {
        public double Size = 1, UpperY = -1.6, UpperBulge = 0, LowerY = 1.6, LowerBulge = 0, CloseY = 0.12, CloseBulge = 0.35;
        public double PupilX = 0, PupilY = 0.04, PupilSize = 0.5, BrowLift = 0, BrowTilt = 0, BrowArch = 0.22, Shine = 1, Cheek = 0;

        public static EyeLook Lerp(EyeLook a, EyeLook b, double t)
        {
            return new EyeLook
            {
                Size = Mx.Lerp(a.Size, b.Size, t),
                UpperY = Mx.Lerp(a.UpperY, b.UpperY, t),
                UpperBulge = Mx.Lerp(a.UpperBulge, b.UpperBulge, t),
                LowerY = Mx.Lerp(a.LowerY, b.LowerY, t),
                LowerBulge = Mx.Lerp(a.LowerBulge, b.LowerBulge, t),
                CloseY = Mx.Lerp(a.CloseY, b.CloseY, t),
                CloseBulge = Mx.Lerp(a.CloseBulge, b.CloseBulge, t),
                PupilX = Mx.Lerp(a.PupilX, b.PupilX, t),
                PupilY = Mx.Lerp(a.PupilY, b.PupilY, t),
                PupilSize = Mx.Lerp(a.PupilSize, b.PupilSize, t),
                BrowLift = Mx.Lerp(a.BrowLift, b.BrowLift, t),
                BrowTilt = Mx.Lerp(a.BrowTilt, b.BrowTilt, t),
                BrowArch = Mx.Lerp(a.BrowArch, b.BrowArch, t),
                Shine = Mx.Lerp(a.Shine, b.Shine, t),
                Cheek = Mx.Lerp(a.Cheek, b.Cheek, t)
            };
        }
    }

    class Look
    {
        public EyeLook Left = new EyeLook(), Right = new EyeLook();
        public double Tilt = 0, Blush = 0, BeakScale = 1, BeakLift = 0;

        public static Look Lerp(Look a, Look b, double t)
        {
            return new Look
            {
                Left = EyeLook.Lerp(a.Left, b.Left, t),
                Right = EyeLook.Lerp(a.Right, b.Right, t),
                Tilt = Mx.Lerp(a.Tilt, b.Tilt, t),
                Blush = Mx.Lerp(a.Blush, b.Blush, t),
                BeakScale = Mx.Lerp(a.BeakScale, b.BeakScale, t),
                BeakLift = Mx.Lerp(a.BeakLift, b.BeakLift, t)
            };
        }

        static double Deg(double d) { return d * Math.PI / 180.0; }

        public static Look Of(string mood)
        {
            switch (mood)
            {
                case "curious":
                    return new Look
                    {
                        Tilt = Deg(6),
                        Left = new EyeLook { PupilX = 0.12, PupilY = -0.06, BrowLift = 0.25, BrowArch = 0.3 },
                        Right = new EyeLook { Size = 1.17, PupilX = 0.12, PupilY = -0.06, BrowLift = 0.9, BrowArch = 0.36 },
                        BeakScale = 0.95
                    };
                case "thinking":
                    return new Look
                    {
                        Tilt = Deg(-3.5),
                        Left = new EyeLook { PupilX = -0.26, PupilY = -0.5, PupilSize = 0.44, BrowLift = -0.1, BrowTilt = -0.5, BrowArch = 0.15 },
                        Right = new EyeLook { PupilX = -0.26, PupilY = -0.5, PupilSize = 0.44, BrowLift = 1.0, BrowTilt = 0.2, BrowArch = 0.34 },
                        BeakScale = 0.88
                    };
                case "encouraging":
                    return new Look
                    {
                        Left = new EyeLook { UpperY = -1.3, LowerY = 0.8, LowerBulge = -0.35, PupilSize = 0.6, BrowLift = 0.85, BrowArch = 0.42, Shine = 1.25, Cheek = 1 },
                        Right = new EyeLook { UpperY = -1.3, LowerY = 0.8, LowerBulge = -0.35, PupilSize = 0.6, BrowLift = 0.85, BrowArch = 0.42, Shine = 1.25, Cheek = 1 },
                        Blush = 0.3,
                        BeakScale = 1.06
                    };
                case "pleased":
                    return new Look
                    {
                        Left = new EyeLook { UpperY = -0.1, UpperBulge = -1.1, LowerY = -0.1, LowerBulge = -1.1, CloseY = -0.1, CloseBulge = -1.1, BrowLift = 0.9, BrowArch = 0.38 },
                        Right = new EyeLook { UpperY = -0.1, UpperBulge = -1.1, LowerY = -0.1, LowerBulge = -1.1, CloseY = -0.1, CloseBulge = -1.1, BrowLift = 0.9, BrowArch = 0.38 },
                        Blush = 0.5,
                        BeakScale = 1.08
                    };
                case "comforting":
                    return new Look
                    {
                        Tilt = Deg(-4),
                        Left = new EyeLook { UpperY = -1.3, LowerY = 1.3, PupilSize = 0.72, PupilY = 0.04, BrowLift = 0.2, BrowTilt = 1.0, BrowArch = 0.18, Shine = 1.4 },
                        Right = new EyeLook { UpperY = -1.3, LowerY = 1.3, PupilSize = 0.72, PupilY = 0.04, BrowLift = 0.2, BrowTilt = 1.0, BrowArch = 0.18, Shine = 1.4 },
                        Blush = 0.25,
                        BeakScale = 0.94
                    };
                default:
                    return new Look();
            }
        }
    }

    class OwlColors
    {
        public Color Body, Deep, Belly, Face, Cheek, Paper, Ink, Beak, BeakLow, Mouth, Blush, Brow, Lid, Shadow, Mark;

        static double Contrast(Color a, Color b)
        {
            double la = Mx.Luminance(a), lb = Mx.Luminance(b);
            return (Math.Max(la, lb) + 0.05) / (Math.Min(la, lb) + 0.05);
        }

        public OwlColors(Palette p)
        {
            bool dark = Mx.Luminance(p.Text) > Mx.Luminance(p.Surface);
            Paper = dark ? p.Text : p.Surface;
            Ink = dark ? p.Surface : p.Text;
            Body = p.Violet;
            Deep = p.Accent;
            Belly = Mx.LerpColor(p.Violet, Paper, 0.5);
            Face = Mx.LerpColor(p.Accent, Ink, 0.3);
            Cheek = Mx.LerpColor(Face, Body, 0.55);
            Beak = p.Awake;
            BeakLow = Mx.LerpColor(p.Awake, Ink, 0.15);
            Mouth = Mx.LerpColor(p.Awake, Ink, 0.6);
            Blush = p.Awake;
            Brow = Mx.LerpColor(p.Accent, Ink, 0.45);
            Lid = Contrast(Face, Paper) >= Contrast(Face, Ink) ? Paper : Ink;
            Shadow = Mx.WithAlpha(p.Accent, 0.16);
            Mark = Mx.WithAlpha(p.Accent, 0.45);
        }
    }

    static class OwlPainter
    {
        public static void Draw(Canvas canvas, double w, double h, OwlColors c, Look look, double blink, double breath, double beakOpen)
        {
            double s = Math.Min(w, h) / 100.0;
            canvas.Translate((w - 100 * s) / 2, (h - 100 * s) / 2);
            canvas.Scale(s);

            canvas.DrawOval(24, 93.6, 76, 98.4, Paint.Fill(c.Shadow));

            canvas.Save();
            canvas.Translate(50, 95);
            canvas.Scale(1 + 0.02 * breath);
            canvas.Translate(-50, -95);

            DrawBody(canvas, c);

            canvas.Save();
            canvas.Translate(50, 60);
            canvas.Rotate(look.Tilt);
            canvas.Translate(-50, -60);
            DrawHead(canvas, c, look, blink, beakOpen);
            canvas.Restore();

            canvas.Restore();
        }

        static void Mirror(Canvas canvas)
        {
            canvas.Translate(100, 0);
            canvas.Scale(-1, 1);
        }

        static void DrawBody(Canvas canvas, OwlColors c)
        {
            for (int i = 0; i < 2; i++)
            {
                canvas.Save();
                if (i == 1) Mirror(canvas);
                canvas.DrawOval(33, 91.5, 45, 97.2, Paint.Fill(c.Beak));
                canvas.Restore();
            }

            var body = new Path();
            body.MoveTo(50, 44);
            body.CubicTo(70, 44, 81, 58, 81, 74);
            body.CubicTo(81, 87, 68, 94, 50, 94);
            body.CubicTo(32, 94, 19, 87, 19, 74);
            body.CubicTo(19, 58, 30, 44, 50, 44);
            body.Close();
            canvas.DrawPath(body, Paint.Fill(c.Body));

            for (int i = 0; i < 2; i++)
            {
                canvas.Save();
                if (i == 1) Mirror(canvas);
                var wing = new Path();
                wing.MoveTo(25.5, 55);
                wing.CubicTo(18, 63, 18, 80, 29, 88.5);
                wing.CubicTo(33.5, 79, 33.5, 64, 25.5, 55);
                wing.Close();
                canvas.DrawPath(wing, Paint.Fill(c.Deep));
                canvas.Restore();
            }

            canvas.DrawOval(32, 59, 68, 93, Paint.Fill(c.Belly));

            var mark = Paint.Line(c.Mark, 1.3);
            double[][] rows = new double[][]
            {
                new double[] { 68.5, 43, 50, 57 },
                new double[] { 75.5, 39.5, 46.5, 53.5, 60.5 },
                new double[] { 82.5, 43, 50, 57 }
            };
            foreach (var row in rows)
            {
                for (int k = 1; k < row.Length; k++)
                {
                    var p = new Path();
                    p.MoveTo(row[k] - 3.2, row[0]);
                    p.QuadraticBezierTo(row[k], row[0] + 3.6, row[k] + 3.2, row[0]);
                    canvas.DrawPath(p, mark);
                }
            }
        }

        static void DrawHead(Canvas canvas, OwlColors c, Look look, double blink, double beakOpen)
        {
            for (int i = 0; i < 2; i++)
            {
                canvas.Save();
                if (i == 1) Mirror(canvas);
                var tuft = new Path();
                tuft.MoveTo(18.5, 31);
                tuft.QuadraticBezierTo(13.5, 16, 19.5, 6.5);
                tuft.QuadraticBezierTo(31, 9, 41.5, 15.5);
                tuft.Close();
                canvas.DrawPath(tuft, Paint.Fill(c.Body));
                var inner = new Path();
                inner.MoveTo(21.5, 27);
                inner.QuadraticBezierTo(19, 17, 22, 11.5);
                inner.QuadraticBezierTo(29, 14, 35.5, 18.5);
                inner.Close();
                canvas.DrawPath(inner, Paint.Fill(c.Deep));
                canvas.Restore();
            }

            canvas.DrawOval(16, 12, 84, 62, Paint.Fill(c.Body));

            if (look.Blush > 0.01)
            {
                var blush = Paint.Fill(Mx.WithAlpha(c.Blush, 0.6 * look.Blush));
                canvas.DrawOval(23.3, 49.1, 31.7, 53.9, blush);
                canvas.DrawOval(68.3, 49.1, 76.7, 53.9, blush);
            }

            canvas.DrawCircle(34, 37, 15.5, Paint.Fill(c.Face));
            canvas.DrawCircle(66, 37, 15.5, Paint.Fill(c.Face));

            DrawEye(canvas, c, look.Left, 34, 37, 10.5, blink);
            DrawEye(canvas, c, look.Right, 66, 37, 10.5, blink);
            DrawBrow(canvas, c, look.Left, -1, 34, 37, 10.5);
            DrawBrow(canvas, c, look.Right, 1, 66, 37, 10.5);

            DrawBeak(canvas, c, look, beakOpen);
        }

        static Path Aperture(double uY, double uB, double lY, double lB)
        {
            const double s = 1.5;
            double ue = uY - uB * s * s, uc = 2 * uY - ue;
            double le = lY - lB * s * s, lc = 2 * lY - le;
            var p = new Path();
            p.MoveTo(-s, ue);
            p.QuadraticBezierTo(0, uc, s, ue);
            p.LineTo(s, le);
            p.QuadraticBezierTo(0, lc, -s, le);
            p.Close();
            return p;
        }

        static Path LidLine(double yc, double b, double span)
        {
            double ye = yc - b * span * span;
            var p = new Path();
            p.MoveTo(-span, ye);
            p.QuadraticBezierTo(0, 2 * yc - ye, span, ye);
            return p;
        }

        static void DrawEye(Canvas canvas, OwlColors c, EyeLook e, double cx, double cy, double r0, double blink)
        {
            double uY = Mx.Lerp(e.UpperY, e.CloseY, blink), uB = Mx.Lerp(e.UpperBulge, e.CloseBulge, blink);
            double lY = Mx.Lerp(e.LowerY, e.CloseY, blink), lB = Mx.Lerp(e.LowerBulge, e.CloseBulge, blink);
            double gap = lY - uY;
            double closure = Mx.Clamp(1 - gap / 0.9, 0, 1);

            if (e.Cheek > 0.01)
            {
                canvas.Save();
                var discClip = new Path();
                discClip.AddOval(cx - 15.5, cy - 15.5, cx + 15.5, cy + 15.5);
                canvas.ClipPath(discClip);
                canvas.Translate(cx, cy);
                canvas.Scale(r0 * e.Size);
                const double X = 2.4;
                double ye = e.LowerY - e.LowerBulge * X * X;
                var cheek = new Path();
                cheek.MoveTo(-X, ye);
                cheek.QuadraticBezierTo(0, 2 * e.LowerY - ye, X, ye);
                cheek.LineTo(X, 4);
                cheek.LineTo(-X, 4);
                cheek.Close();
                canvas.DrawPath(cheek, Paint.Fill(Mx.LerpColor(c.Face, c.Cheek, e.Cheek)));
                canvas.Restore();
            }

            canvas.Save();
            canvas.Translate(cx, cy);
            canvas.Scale(r0 * e.Size);

            if (gap > 0.03)
            {
                canvas.Save();
                var disc = new Path();
                disc.AddOval(-1, -1, 1, 1);
                canvas.ClipPath(disc);
                canvas.ClipPath(Aperture(uY, uB, lY, lB));
                canvas.DrawCircle(0, 0, 1, Paint.Fill(c.Paper));
                double ps = e.PupilSize;
                canvas.DrawCircle(e.PupilX, e.PupilY, ps, Paint.Fill(c.Ink));
                double hr = 0.34 * ps * e.Shine;
                canvas.DrawCircle(e.PupilX - 0.38 * ps, e.PupilY - 0.4 * ps, hr, Paint.Fill(c.Paper));
                double second = Mx.Clamp((e.Shine - 1) * 4, 0, 1);
                if (second > 0.01)
                    canvas.DrawCircle(e.PupilX + 0.42 * ps, e.PupilY + 0.44 * ps, 0.14 * ps * e.Shine, Paint.Fill(Mx.WithAlpha(c.Paper, 0.9 * second)));
                canvas.Restore();
            }

            canvas.Save();
            var clip = new Path();
            clip.AddOval(-1.04, -1.04, 1.04, 1.04);
            canvas.ClipPath(clip);
            double span = Mx.Lerp(1.2, 0.82, closure);
            double lineAlpha = Mx.Clamp(closure * 1.7 - 0.2, 0, 1);
            var lid = Paint.Line(Mx.WithAlpha(c.Lid, lineAlpha), Mx.Lerp(0.1, 0.24, closure));
            canvas.DrawPath(LidLine(uY, uB, span), lid);
            canvas.DrawPath(LidLine(lY, lB, span), lid);
            canvas.Restore();

            canvas.Restore();
        }

        static void DrawBrow(Canvas canvas, OwlColors c, EyeLook e, int side, double cx, double cy, double r0)
        {
            double r = r0 * e.Size;
            double yb = cy - r * (1.38 + 0.28 * e.BrowLift);
            double xi = cx - side * r * 0.6;
            double xo = cx + side * r * 0.95;
            double yi = yb - e.BrowTilt * 0.25 * r;
            double yo = yb + e.BrowTilt * 0.25 * r;
            var p = new Path();
            p.MoveTo(xi, yi);
            p.QuadraticBezierTo((xi + xo) / 2, (yi + yo) / 2 - e.BrowArch * r * 2, xo, yo);
            canvas.DrawPath(p, Paint.Line(c.Brow, 0.26 * r));
        }

        static Path BeakShape(double cx, double top, double k)
        {
            var p = new Path();
            p.MoveTo(cx - 4.2 * k, top + 0.6 * k);
            p.QuadraticBezierTo(cx, top - 1.2 * k, cx + 4.2 * k, top + 0.6 * k);
            p.QuadraticBezierTo(cx + 3.1 * k, top + 6.2 * k, cx, top + 10 * k);
            p.QuadraticBezierTo(cx - 3.1 * k, top + 6.2 * k, cx - 4.2 * k, top + 0.6 * k);
            p.Close();
            return p;
        }

        static void DrawBeak(Canvas canvas, OwlColors c, Look look, double open)
        {
            double k = look.BeakScale;
            double top = 41.4;
            var shape = BeakShape(50, top, k);
            double cut = top + 6.2 * k;
            double d = open * 2.5 * k;
            double edge = 0.9 * k;

            canvas.DrawPath(shape, Paint.Fill(c.Beak));
            canvas.DrawPath(shape, Paint.Line(c.Beak, edge));

            if (d > 0.01)
            {
                canvas.Save();
                canvas.ClipRect(0, cut, 100, cut + d);
                canvas.DrawPath(shape, Paint.Fill(c.Mouth));
                canvas.DrawPath(shape, Paint.Line(c.Mouth, edge));
                canvas.Translate(0, d);
                canvas.DrawPath(shape, Paint.Fill(c.Mouth));
                canvas.DrawPath(shape, Paint.Line(c.Mouth, edge));
                canvas.Restore();
            }

            canvas.Save();
            canvas.Translate(0, d);
            canvas.ClipRect(0, cut, 100, 100);
            canvas.DrawPath(shape, Paint.Fill(c.BeakLow));
            canvas.DrawPath(shape, Paint.Line(c.BeakLow, edge));
            canvas.Restore();
        }
    }
}

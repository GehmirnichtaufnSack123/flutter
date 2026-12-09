using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;

namespace OwlPreview
{
    static class Mx
    {
        public static double Lerp(double a, double b, double t) { return a + (b - a) * t; }
        public static double Clamp(double v, double lo, double hi) { return v < lo ? lo : (v > hi ? hi : v); }
        public static Color LerpColor(Color a, Color b, double t)
        {
            return Color.FromArgb(
                (int)Math.Round(Lerp(a.A, b.A, t)),
                (int)Math.Round(Lerp(a.R, b.R, t)),
                (int)Math.Round(Lerp(a.G, b.G, t)),
                (int)Math.Round(Lerp(a.B, b.B, t)));
        }
        public static Color WithAlpha(Color c, double alpha)
        {
            return Color.FromArgb((int)Math.Round(Clamp(alpha, 0, 1) * 255), c.R, c.G, c.B);
        }
        static double Lin(int v)
        {
            double s = v / 255.0;
            return s <= 0.03928 ? s / 12.92 : Math.Pow((s + 0.055) / 1.055, 2.4);
        }
        public static double Luminance(Color c) { return 0.2126 * Lin(c.R) + 0.7152 * Lin(c.G) + 0.0722 * Lin(c.B); }
    }

    class Palette
    {
        public Color Background, Surface, SurfaceRaised, Text, TextMuted, Accent, Violet, Success, Warning, Danger, Sleep, Awake, Bed;
        static Color H(int rgb) { return Color.FromArgb(255, (rgb >> 16) & 255, (rgb >> 8) & 255, rgb & 255); }
        public static Palette Light = new Palette
        {
            Background = H(0xF7F4FA), Surface = H(0xFFFEFF), SurfaceRaised = H(0xF0EAF6), Text = H(0x2C2533),
            TextMuted = H(0x716879), Accent = H(0x7655A5), Violet = H(0x9B80C5), Success = H(0x357A51),
            Warning = H(0x926400), Danger = H(0xB63F4C), Sleep = H(0x8163B9), Awake = H(0xC8754B), Bed = H(0x796A86)
        };
        public static Palette Dark = new Palette
        {
            Background = H(0x0D0A14), Surface = H(0x191522), SurfaceRaised = H(0x241D30), Text = H(0xF0E6FF),
            TextMuted = H(0xB4A9C3), Accent = H(0xC5A7FF), Violet = H(0xE2C7FF), Success = H(0xA1D6B0),
            Warning = H(0xE7C58A), Danger = H(0xEFA5A5), Sleep = H(0xB49AF2), Awake = H(0xE5B58D), Bed = H(0x817092)
        };
    }

    class Op { public char K; public double A, B, C, D, E, F; }

    class Path
    {
        public List<Op> Ops = new List<Op>();
        public void MoveTo(double x, double y) { Ops.Add(new Op { K = 'M', A = x, B = y }); }
        public void LineTo(double x, double y) { Ops.Add(new Op { K = 'L', A = x, B = y }); }
        public void QuadraticBezierTo(double x1, double y1, double x2, double y2) { Ops.Add(new Op { K = 'Q', A = x1, B = y1, C = x2, D = y2 }); }
        public void CubicTo(double x1, double y1, double x2, double y2, double x3, double y3) { Ops.Add(new Op { K = 'C', A = x1, B = y1, C = x2, D = y2, E = x3, F = y3 }); }
        public void AddOval(double l, double t, double r, double b) { Ops.Add(new Op { K = 'O', A = l, B = t, C = r, D = b }); }
        public void Close() { Ops.Add(new Op { K = 'Z' }); }

        public GraphicsPath ToGp()
        {
            var gp = new GraphicsPath(FillMode.Winding);
            double sx = 0, sy = 0, cx = 0, cy = 0;
            bool open = false;
            foreach (var o in Ops)
            {
                switch (o.K)
                {
                    case 'M':
                        if (open) gp.StartFigure();
                        sx = cx = o.A; sy = cy = o.B; open = true;
                        break;
                    case 'L':
                        gp.AddLine((float)cx, (float)cy, (float)o.A, (float)o.B);
                        cx = o.A; cy = o.B;
                        break;
                    case 'Q':
                        {
                            double c1x = cx + 2.0 / 3.0 * (o.A - cx), c1y = cy + 2.0 / 3.0 * (o.B - cy);
                            double c2x = o.C + 2.0 / 3.0 * (o.A - o.C), c2y = o.D + 2.0 / 3.0 * (o.B - o.D);
                            gp.AddBezier((float)cx, (float)cy, (float)c1x, (float)c1y, (float)c2x, (float)c2y, (float)o.C, (float)o.D);
                            cx = o.C; cy = o.D;
                        }
                        break;
                    case 'C':
                        gp.AddBezier((float)cx, (float)cy, (float)o.A, (float)o.B, (float)o.C, (float)o.D, (float)o.E, (float)o.F);
                        cx = o.E; cy = o.F;
                        break;
                    case 'O':
                        gp.StartFigure();
                        gp.AddEllipse((float)o.A, (float)o.B, (float)(o.C - o.A), (float)(o.D - o.B));
                        gp.StartFigure();
                        break;
                    case 'Z':
                        gp.CloseFigure();
                        cx = sx; cy = sy;
                        break;
                }
            }
            return gp;
        }
    }

    class Paint
    {
        public Color Color;
        public bool Stroke;
        public double Width;
        public static Paint Fill(Color c) { return new Paint { Color = c }; }
        public static Paint Line(Color c, double w) { return new Paint { Color = c, Stroke = true, Width = w }; }
    }

    class Canvas
    {
        public Graphics G;
        Stack<GraphicsState> st = new Stack<GraphicsState>();
        public Canvas(Graphics g)
        {
            G = g;
            G.SmoothingMode = SmoothingMode.AntiAlias;
            G.PixelOffsetMode = PixelOffsetMode.HighQuality;
        }
        public void Save() { st.Push(G.Save()); }
        public void Restore() { G.Restore(st.Pop()); }
        public void Translate(double dx, double dy) { G.TranslateTransform((float)dx, (float)dy); }
        public void Rotate(double rad) { G.RotateTransform((float)(rad * 180.0 / Math.PI)); }
        public void Scale(double sx, double sy) { G.ScaleTransform((float)sx, (float)sy); }
        public void Scale(double s) { Scale(s, s); }
        public void ClipPath(Path p) { using (var gp = p.ToGp()) G.SetClip(gp, CombineMode.Intersect); }
        public void ClipRect(double l, double t, double r, double b)
        {
            G.SetClip(new RectangleF((float)l, (float)t, (float)(r - l), (float)(b - t)), CombineMode.Intersect);
        }
        public void DrawPath(Path p, Paint paint) { using (var gp = p.ToGp()) DrawGp(gp, paint); }
        void DrawGp(GraphicsPath gp, Paint paint)
        {
            if (paint.Stroke)
            {
                using (var pen = new Pen(paint.Color, (float)paint.Width) { StartCap = LineCap.Round, EndCap = LineCap.Round, LineJoin = LineJoin.Round })
                    G.DrawPath(pen, gp);
            }
            else
            {
                using (var br = new SolidBrush(paint.Color)) G.FillPath(br, gp);
            }
        }
        public void DrawOval(double l, double t, double r, double b, Paint paint)
        {
            var p = new Path(); p.AddOval(l, t, r, b); DrawPath(p, paint);
        }
        public void DrawCircle(double cx, double cy, double r, Paint paint) { DrawOval(cx - r, cy - r, cx + r, cy + r, paint); }
    }
}

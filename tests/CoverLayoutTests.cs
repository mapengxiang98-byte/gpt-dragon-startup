using System;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using GPTDragonStartup;

internal static class CoverLayoutTests
{
    static void Require(bool value, string message) { if (!value) throw new Exception(message); }
    static void Near(double actual, double expected) { Require(Math.Abs(actual - expected) < 0.000001, "Unexpected crop coordinate: " + actual); }
    static byte[] Render(RightAnchoredCoverPanel panel, int width, int height)
    {
        panel.Measure(new Size(width, height));
        panel.Arrange(new Rect(0, 0, width, height));
        panel.UpdateLayout();
        var bitmap = new RenderTargetBitmap(width, height, 96, 96, PixelFormats.Pbgra32);
        bitmap.Render(panel);
        Console.WriteLine("Rendered viewport " + width + "x" + height);
        var pixels = new byte[width * height * 4];
        bitmap.CopyPixels(pixels, width * 4, 0);
        for (int i = 3; i < pixels.Length; i += 4) Require(pixels[i] == 255, "Unfilled viewport pixel in " + width + "x" + height + " at " + ((i / 4) % width) + "," + ((i / 4) / width) + " alpha=" + pixels[i]);
        return pixels;
    }
    static void Pixel(byte[] bytes, int width, int x, int y, Color expected)
    {
        int p = (y * width + x) * 4;
        Require(bytes[p] == expected.B && bytes[p + 1] == expected.G && bytes[p + 2] == expected.R, "Wrong crop at " + x + "," + y);
    }
    [STAThread]
    static int Main()
    {
        // Opaque full-image base prevents translucent antialiased seams between colored landmarks.
        // Colored landmarks distinguish left/right anchoring and vertical centering.
        var drawing = new DrawingGroup();
        drawing.Children.Add(new GeometryDrawing(Brushes.Red, null, new RectangleGeometry(new Rect(0, 0, 1920, 1080))));
        drawing.Children.Add(new GeometryDrawing(Brushes.Green, null, new RectangleGeometry(new Rect(640, 0, 640, 1080))));
        drawing.Children.Add(new GeometryDrawing(Brushes.Blue, null, new RectangleGeometry(new Rect(1280, 0, 640, 1080))));
        drawing.Children.Add(new GeometryDrawing(Brushes.Yellow, null, new RectangleGeometry(new Rect(0, 0, 1920, 180))));
        drawing.Children.Add(new GeometryDrawing(Brushes.Magenta, null, new RectangleGeometry(new Rect(0, 900, 1920, 180))));
        var panel = new RightAnchoredCoverPanel();
        panel.Children.Add(new Image { Source = new DrawingImage(drawing), Stretch = Stretch.Fill });
        var original = Render(panel, 192, 108);
        Pixel(original, 192, 1, 54, Colors.Red); Pixel(original, 192, 190, 54, Colors.Blue);
        var square = Render(panel, 100, 100);
        Pixel(square, 100, 1, 50, Colors.Green); Pixel(square, 100, 98, 50, Colors.Blue);
        Pixel(square, 100, 50, 1, Colors.Yellow); Pixel(square, 100, 50, 98, Colors.Magenta);
        var wide = Render(panel, 300, 100);
        Pixel(wide, 300, 150, 1, Colors.Green); Pixel(wide, 300, 150, 98, Colors.Green);
        Pixel(wide, 300, 1, 50, Colors.Red); Pixel(wide, 300, 298, 50, Colors.Blue);
        var portrait = Render(panel, 50, 150);
        Pixel(portrait, 50, 1, 75, Colors.Blue); Pixel(portrait, 50, 48, 75, Colors.Blue);
        foreach (var size in new[] { new Size(1920,1080), new Size(1080,1920), new Size(3440,1440), new Size(1279,721), new Size(800,800) })
        {
            var f = RightAnchoredCoverPanel.Frame(size);
            Near(f.Right, size.Width); Near(f.Top + f.Height / 2, size.Height / 2);
            Near(f.Width / f.Height, 16.0 / 9.0);
            Require(f.Left <= 0.000001 && f.Top <= 0.000001 && f.Bottom >= size.Height - 0.000001, "Viewport not covered");
        }
        Console.WriteLine("Windows: rendered resize, full coverage, right edge, and vertical centering passed.");
        return 0;
    }
}

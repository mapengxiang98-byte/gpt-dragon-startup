using System;
using System.Windows;
using System.Windows.Controls;

namespace GPTDragonStartup
{
    // All bundled video and still assets share the same 1920:1080 composition.
    // One viewport crops every media layer identically, including crossfades.
    public sealed class RightAnchoredCoverPanel : Panel
    {
        public RightAnchoredCoverPanel() { ClipToBounds = true; }

        public static Rect Frame(Size viewport)
        {
            double scale = Math.Max(viewport.Width / 1920.0, viewport.Height / 1080.0);
            double width = 1920.0 * scale, height = 1080.0 * scale;
            return new Rect(viewport.Width - width, (viewport.Height - height) / 2.0, width, height);
        }

        protected override Size MeasureOverride(Size available)
        {
            var size = new Size(double.IsInfinity(available.Width) ? 1920 : available.Width,
                                double.IsInfinity(available.Height) ? 1080 : available.Height);
            var frame = Frame(size);
            foreach (UIElement child in InternalChildren) child.Measure(frame.Size);
            return size;
        }

        protected override Size ArrangeOverride(Size finalSize)
        {
            var frame = Frame(finalSize);
            foreach (UIElement child in InternalChildren) child.Arrange(frame);
            return finalSize;
        }
    }
}

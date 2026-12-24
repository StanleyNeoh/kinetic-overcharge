using System;
using System.IO;
using System.Text;

// Local listening copies only. Each layer is a slice of a PCM24 recording in GDC 2026 Part 9.
public sealed class SonnissPreview {
    const int Rate = 48000;
    double[] mix = new double[0];

    static double Fade(double position) {
        return position >= 1 ? 1 : position <= 0 ? 0 : .5 - .5 * Math.Cos(position * Math.PI);
    }

    static double[] ReadMono(string path, double start, double end, out int hz) {
        using (var reader = new BinaryReader(File.OpenRead(path))) {
            reader.BaseStream.Position = 12;
            int channels = 0;
            hz = 0;
            while (true) {
                string tag = Encoding.ASCII.GetString(reader.ReadBytes(4));
                int size = reader.ReadInt32();
                long next = reader.BaseStream.Position + size + (size & 1);
                if (tag == "fmt ") {
                    int format = reader.ReadUInt16();
                    channels = reader.ReadUInt16();
                    hz = reader.ReadInt32();
                    reader.ReadInt32();
                    reader.ReadUInt16();
                    if ((format != 1 && format != 65534) || reader.ReadUInt16() != 24)
                        throw new InvalidDataException("Expected 24-bit PCM in " + path);
                }
                if (tag == "data") {
                    int first = (int)(start * hz);
                    int count = (int)(end * hz) - first;
                    if (count <= 0 || first < 0 || first + count > size / (channels * 3))
                        throw new InvalidDataException("Check edit times for " + path);
                    reader.BaseStream.Position += first * channels * 3;
                    byte[] bytes = reader.ReadBytes(count * channels * 3);
                    double[] raw = new double[count];
                    int at = 0;
                    for (int i = 0; i < count; i++) {
                        double sum = 0;
                        for (int j = 0; j < channels; j++) {
                            sum += bytes[at] + (bytes[at+1] << 8) + ((sbyte)bytes[at+2] << 16);
                            at += 3;
                        }
                        raw[i] = sum / (8388608.0 * channels);
                    }
                    return raw;
                }
                reader.BaseStream.Position = next;
            }
        }
    }

    // Windowed sinc interpolation keeps the metal transients clear when changing playback rate.
    static double Sample(double[] raw, double position, int radius, double band) {
        double sum = 0;
        int last = Math.Min(raw.Length - 1, (int)position + radius);
        for (int i = Math.Max(0, (int)position - radius); i <= last; i++) {
            double x = (i - position) * Math.PI * band;
            if (Math.Abs(x) >= 8 * Math.PI) continue;
            double sinc = Math.Abs(x) < 1e-8 ? 1 : Math.Sin(x) / x;
            sum += raw[i] * band * sinc * (.5 + .5 * Math.Cos(x / 8));
        }
        return sum;
    }

    public void Layer(string path, double start, double end, double speed, double level,
                      double offset, double fadeIn, double fadeOut, double highPass, double lowPass, double decay) {
        int hz;
        var raw = ReadMono(path, start, end, out hz);
        double step = hz * speed / Rate;
        int count = (int)(raw.Length / step);
        int delay = (int)(offset * Rate);
        if (mix.Length < delay + count) Array.Resize(ref mix, delay + count);
        var layer = new double[count];
        double peak = 0, bass = 0, filtered = 0, smooth = 0;
        double hp = 1 - Math.Exp(-2 * Math.PI * highPass / Rate);
        double lp = 1 - Math.Exp(-2 * Math.PI * lowPass / Rate);
        double band = .93 / Math.Max(1, step);
        int radius = (int)Math.Ceiling(8 / band);
        for (int i = 0; i < count; i++) {
            double s = Sample(raw, i * step, radius, band);
            bass += hp * (s - bass);
            filtered += lp * (s - bass - filtered);
            smooth += lp * (filtered - smooth);
            double v = smooth * Fade(i / (Rate * fadeIn)) * Fade((count-1-i) / (Rate * fadeOut));
            layer[i] = v * Math.Exp(-decay * i / Rate);
            peak = Math.Max(peak, Math.Abs(layer[i]));
        }
        if (peak < 1e-6) throw new InvalidDataException("Silent layer in " + path);
        for (int i = 0; i < count; i++) mix[i+delay] += layer[i] * level / peak;
    }

    public void Save(string path, double db) {
        // Level by the loudest 50 ms, with headroom for brief transients.
        double peak = 0, maxRms = 0, power = 0;
        int window = Rate / 20;
        for (int i = 0; i < mix.Length; i++) {
            power += mix[i] * mix[i];
            if (i >= window) power -= mix[i-window] * mix[i-window];
            maxRms = Math.Max(maxRms, Math.Sqrt(Math.Max(0, power) / window));
            peak = Math.Max(peak, Math.Abs(mix[i]));
        }
        double gain = Math.Min(.78 / peak, Math.Pow(10, db / 20) / maxRms);
        using (var w = new BinaryWriter(File.Create(path))) {
            w.Write(Encoding.ASCII.GetBytes("RIFF"));
            w.Write(36 + mix.Length * 2);
            w.Write(Encoding.ASCII.GetBytes("WAVEfmt "));
            w.Write(16);
            w.Write((short)1);
            w.Write((short)1);
            w.Write(Rate);
            w.Write(Rate * 2);
            w.Write((short)2);
            w.Write((short)16);
            w.Write(Encoding.ASCII.GetBytes("data"));
            w.Write(2 * mix.Length);
            foreach (double sample in mix) w.Write((short)Math.Round(sample * 32767 * gain));
        }
    }
}

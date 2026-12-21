// GTA VI Khmer fan translation - mod builder (runs inside Windows PowerShell, nothing to install).
// It reads the game text from the player's OWN game (converted by vicerpf), puts our Khmer lines in,
// and rebuilds the start-up tables and fonts from the player's own files plus our patches.
using System;
using System.Collections.Generic;
using System.IO;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;

public static class KhmerBuilder
{
    public class Table { public List<string> Keys = new List<string>(); public Dictionary<string, string> Map = new Dictionary<string, string>(); }
    static readonly UTF8Encoding Utf8 = new UTF8Encoding(false);
    static readonly Regex PolishLetters = new Regex("[\u0104\u0105\u0106\u0107\u0118\u0119\u0141\u0142\u0143\u0144\u00D3\u00F3\u015A\u015B\u0179\u017A\u017B\u017C]");

    // ---- flat JSON {"label": "text", ...} ----
    public static Table ReadTable(string path)
    {
        string s = File.ReadAllText(path, Utf8); int i = 0; Table t = new Table();
        Skip(s, ref i); Expect(s, ref i, '{'); Skip(s, ref i);
        if (s[i] == '}') return t;
        while (true)
        {
            Skip(s, ref i); string k = Str(s, ref i); Skip(s, ref i); Expect(s, ref i, ':'); Skip(s, ref i);
            string v = Str(s, ref i);
            if (!t.Map.ContainsKey(k)) t.Keys.Add(k);
            t.Map[k] = v; Skip(s, ref i);
            if (s[i] == ',') { i++; continue; }
            Expect(s, ref i, '}'); return t;
        }
    }
    static void Skip(string s, ref int i) { while (i < s.Length && char.IsWhiteSpace(s[i])) i++; }
    static void Expect(string s, ref int i, char c) { if (i >= s.Length || s[i] != c) throw new Exception("bad JSON near " + i); i++; }
    static string Str(string s, ref int i)
    {
        Expect(s, ref i, '"'); StringBuilder b = new StringBuilder();
        while (true)
        {
            char c = s[i++];
            if (c == '"') return b.ToString();
            if (c != '\\') { b.Append(c); continue; }
            char e = s[i++];
            switch (e)
            {
                case 'n': b.Append('\n'); break; case 't': b.Append('\t'); break; case 'r': b.Append('\r'); break;
                case 'b': b.Append('\b'); break; case 'f': b.Append('\f'); break;
                case 'u': b.Append((char)Convert.ToInt32(s.Substring(i, 4), 16)); i += 4; break;
                default: b.Append(e); break;
            }
        }
    }
    public static void WriteTable(string path, Table t)
    {
        StringBuilder b = new StringBuilder("{\n"); bool first = true;
        foreach (string k in t.Keys)
        {
            if (!first) b.Append(",\n"); first = false;
            b.Append("  "); Quote(b, k); b.Append(": "); Quote(b, t.Map[k]);
        }
        b.Append("\n}");
        Directory.CreateDirectory(Path.GetDirectoryName(path)); File.WriteAllText(path, b.ToString(), Utf8);
    }
    static void Quote(StringBuilder b, string s)
    {
        b.Append('"');
        foreach (char c in s)
        {
            if (c == '"') b.Append("\\\""); else if (c == '\\') b.Append("\\\\");
            else if (c == '\n') b.Append("\\n"); else if (c == '\r') b.Append("\\r"); else if (c == '\t') b.Append("\\t");
            else if (c < 0x20) b.Append("\\u").Append(((int)c).ToString("x4"));
            else b.Append(c);
        }
        b.Append('"');
    }

    // ---- binary patch: copy from the player's own original file, or add our bytes ----
    public static void ApplyPatch(string basePath, string patchPath, string outPath)
    {
        byte[] a = File.ReadAllBytes(basePath), p = File.ReadAllBytes(patchPath);
        if (Encoding.ASCII.GetString(p, 0, 4) != "KPT1") throw new Exception("not a patch: " + patchPath);
        SHA256 h = SHA256.Create();
        if ((long)BitConverter.ToUInt64(p, 4) != a.Length || !Same(h.ComputeHash(a), p, 12))
            throw new Exception("GAME_VERSION: " + Path.GetFileName(basePath) + " is not the file this translation was made for");
        long lb = (long)BitConverter.ToUInt64(p, 44); int n = BitConverter.ToInt32(p, 84), o = 88;
        MemoryStream m = new MemoryStream((int)lb);
        for (int k = 0; k < n; k++)
        {
            if (p[o] == 0) { long off = (long)BitConverter.ToUInt64(p, o + 1); int ln = BitConverter.ToInt32(p, o + 9); m.Write(a, (int)off, ln); o += 13; }
            else { int ln = BitConverter.ToInt32(p, o + 1); m.Write(p, o + 5, ln); o += 5 + ln; }
        }
        byte[] r = m.ToArray();
        if (r.Length != lb || !Same(h.ComputeHash(r), p, 52)) throw new Exception("patch result check failed: " + patchPath);
        Directory.CreateDirectory(Path.GetDirectoryName(outPath)); File.WriteAllBytes(outPath, r);
    }
    static bool Same(byte[] x, byte[] p, int o) { for (int i = 0; i < x.Length; i++) if (x[i] != p[o + i]) return false; return true; }

    static Dictionary<string, string> Index(string dir)
    {
        Dictionary<string, string> d = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        foreach (string f in Directory.GetFiles(dir, "*.json", SearchOption.AllDirectories)) d[Path.GetFileName(f)] = f;
        return d;
    }
    static string Unesc(string s)
    {
        StringBuilder b = new StringBuilder();
        for (int i = 0; i < s.Length; i++)
        {
            if (s[i] != '\\' || i + 1 == s.Length) { b.Append(s[i]); continue; }
            char e = s[++i]; b.Append(e == 't' ? '\t' : e == 'n' ? '\n' : e == 'r' ? '\r' : e);
        }
        return b.ToString();
    }

    // files: the package's "files" folder | work: converted game text (work\<part>_en, work\<part>_pl) and
    // work\bases (originals for the patches) | mod: the mod folder to write. Returns a short report.
    public static string Build(string files, string work, string mod)
    {
        Dictionary<string, Dictionary<string, string>> kh = new Dictionary<string, Dictionary<string, string>>();
        Dictionary<string, string> cur = null; int nk = 0;
        foreach (string line in File.ReadAllLines(Path.Combine(files, "khmer_lines.txt"), Utf8))
        {
            if (line.Length == 0) continue;
            if (line.StartsWith("#T\t")) { string[] h = line.Split('\t'); cur = new Dictionary<string, string>(); kh[h[1] + "|" + h[2]] = cur; continue; }
            int tab = line.IndexOf('\t'); cur[line.Substring(0, tab)] = Unesc(line.Substring(tab + 1)); nk++;
        }
        // V3: Khmer goes into the ITALIAN slot. work\<part>_en = English text, work\<part>_it = Italian labels,
        // work\lang_pl = Polish menus (only for the language list rename)
        Dictionary<string, Dictionary<string, string>> idx = new Dictionary<string, Dictionary<string, string>>();
        foreach (string d in new string[] { "lang_en", "lang_it", "lang_pl", "story_en", "story_it", "mg_en", "mg_it" })
            idx[d] = Index(Path.Combine(work, d));
        int kt = 0, rn = 0, pt = 0, placed = 0, missingLabels = 0;
        foreach (string line in File.ReadAllLines(Path.Combine(files, "mod_plan.txt"), Utf8))
        {
            if (line.Length == 0) continue;
            string[] f = line.Split('\t'); string dest = Path.Combine(mod, f[2].Replace('/', '\\')); string name = Path.GetFileName(f[2]);
            if (f[0] == "patch")
            {
                ApplyPatch(Path.Combine(work, "bases", name), Path.Combine(files, "patches", name + ".kpatch"), dest); pt++; continue;
            }
            if (f[0] == "rn")   // the player's own English / Polish table with one label renamed ("Italian" -> "Khmer")
            {
                Dictionary<string, string> ix = idx[f[1]];
                if (!ix.ContainsKey(name)) throw new Exception("GAME_VERSION: table " + name + " not found in your game");
                Table T = File.Exists(dest) ? ReadTable(dest) : ReadTable(ix[name]);
                if (!T.Map.ContainsKey(f[3])) throw new Exception("GAME_VERSION: language name label missing in " + name);
                T.Map[f[3]] = f[4]; WriteTable(dest, T); rn++; continue;
            }
            // "it": Italian labels; Khmer line if we have one, else the English text, else (no English twin) the Italian text
            Dictionary<string, string> ie = idx[f[1] + "_en"], ii = idx[f[1] + "_it"];
            if (!ii.ContainsKey(name)) throw new Exception("GAME_VERSION: table " + name + " not found in your game");
            Table E = ie.ContainsKey(name) ? ReadTable(ie[name]) : new Table();
            Table I = ReadTable(ii[name]);
            Table outT = new Table();
            Dictionary<string, string> k;
            kh.TryGetValue(f[1] + "|" + name, out k);
            if (k != null) foreach (string l in k.Keys) if (!I.Map.ContainsKey(l) || !E.Map.ContainsKey(l)) missingLabels++;
            foreach (string l in I.Keys)
            {
                string v, e;
                outT.Keys.Add(l);
                if (!E.Map.TryGetValue(l, out e)) outT.Map[l] = I.Map[l];
                else if (k != null && k.TryGetValue(l, out v)) { outT.Map[l] = v; placed++; }
                else outT.Map[l] = e;
            }
            kt++;
            WriteTable(dest, outT);
        }
        if (missingLabels > 50) throw new Exception("GAME_VERSION: " + missingLabels + " Khmer lines have no place in your game's text");
        File.Copy(Path.Combine(files, "vicerpf-mod.json"), Path.Combine(mod, "vicerpf-mod.json"), true);
        return "Khmer lines placed: " + placed + " of " + nk + " | Khmer tables " + kt + " | language-list renames " + rn + " | patched files " + pt + " | lines without a place " + missingLabels;
    }
}

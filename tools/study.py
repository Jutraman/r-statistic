#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
资源学习抓取器 —— 把在线书/文档的「结构 + 要点」提取成紧凑文本，供逐条学习。

用法：
    python3 tools/study.py URL                 # 结构概览（标题 + 各级小标题 + 段落首句）
    python3 tools/study.py URL --full          # 更长的段落摘录
    python3 tools/study.py URL --toc           # 只列链接（用于书目录页）
    python3 tools/study.py URL --grep 关键词    # 只保留含关键词的段落

设计目标：输出足够短以便阅读，又足够密以便判断该资源的增量价值。
"""
import re
import sys
import gzip
import argparse
import urllib.request
import urllib.error

UA = ("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
      "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36")

DROP = re.compile(
    r"<(script|style|nav|header|footer|aside|noscript|svg|form)\b[^>]*>.*?</\1>",
    re.S | re.I)
TAG = re.compile(r"<[^>]+>")
ENT = [("&nbsp;", " "), ("&amp;", "&"), ("&lt;", "<"), ("&gt;", ">"),
       ("&quot;", '"'), ("&#39;", "'"), ("&mdash;", "—"), ("&ndash;", "–")]


def fetch(url):
    req = urllib.request.Request(url, headers={"User-Agent": UA,
                                               "Accept-Encoding": "gzip"})
    with urllib.request.urlopen(req, timeout=30) as r:
        raw = r.read()
        if r.headers.get("Content-Encoding") == "gzip":
            try:
                raw = gzip.decompress(raw)
            except Exception:
                pass
        return raw.decode("utf-8", "ignore"), r.geturl()


def clean(s):
    s = TAG.sub(" ", s)
    for a, b in ENT:
        s = s.replace(a, b)
    return re.sub(r"\s+", " ", s).strip()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("url")
    ap.add_argument("--full", action="store_true")
    ap.add_argument("--toc", action="store_true")
    ap.add_argument("--grep")
    ap.add_argument("--code", action="store_true", help="只提取 R 代码块")
    ap.add_argument("--chars", type=int, default=160)
    args = ap.parse_args()

    try:
        html, final = fetch(args.url)
    except urllib.error.HTTPError as e:
        print(f"HTTP {e.code} — 无法抓取"); return 1
    except Exception as e:
        print(f"抓取失败：{e}"); return 1

    m = re.search(r"<title[^>]*>(.*?)</title>", html, re.S | re.I)
    print(f"# {clean(m.group(1)) if m else '(无标题)'}")
    print(f"URL: {final}")
    print(f"HTML: {len(html)} 字节\n")

    if args.toc:
        links = re.findall(r'<a[^>]+href="([^"#]+)"[^>]*>(.*?)</a>', html, re.S | re.I)
        seen = set()
        n = 0
        for href, txt in links:
            t = clean(txt)
            if not t or len(t) < 2 or href in seen:
                continue
            seen.add(href)
            n += 1
            print(f"  [{n}] {t[:70]}  →  {href[:70]}")
        print(f"\n共 {n} 个链接")
        return 0

    if args.code:
        blocks = re.findall(r"<pre[^>]*>(.*?)</pre>", html, re.S | re.I)
        n = 0
        for b in blocks:
            code = clean(b)
            if not code or len(code) < 12:
                continue
            if args.grep and args.grep.lower() not in code.lower():
                continue
            n += 1
            print(f"\n## 代码块 {n}\n{code[:800]}")
        print(f"\n--- 共 {n} 个代码块 ---")
        return 0

    body = DROP.sub(" ", html)
    # 粗定位正文
    mm = re.search(r"<(main|article)\b[^>]*>(.*?)</\1>", body, re.S | re.I)
    if mm:
        body = mm.group(2)

    # 按标题切块
    parts = re.split(r"(<h[1-4][^>]*>.*?</h[1-4]>)", body, flags=re.S | re.I)
    chars = 600 if args.full else args.chars
    blocks = []
    cur_title = "(开头)"
    cur_text = []
    for seg in parts:
        if re.match(r"<h[1-4]", seg.strip(), re.I):
            if cur_text:
                blocks.append((cur_title, " ".join(cur_text)))
            cur_title = clean(seg)
            cur_text = []
        else:
            txt = clean(seg)
            if txt:
                cur_text.append(txt)
    if cur_text:
        blocks.append((cur_title, " ".join(cur_text)))

    total = 0
    for title, text in blocks:
        if args.grep and args.grep.lower() not in (title + text).lower():
            continue
        if not text.strip():
            print(f"\n## {title[:80]}")
            continue
        snippet = text[:chars]
        if len(text) > chars:
            snippet += " …"
        print(f"\n## {title[:80]}")
        print(f"   {snippet}")
        total += 1
    print(f"\n--- 共 {total} 个内容块 ---")
    return 0


if __name__ == "__main__":
    sys.exit(main())

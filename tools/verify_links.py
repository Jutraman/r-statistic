#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
链接批量验证工具 —— 用于定期复查技能包内所有资源是否仍可访问。

用法：
    python3 tools/verify_links.py                      # 验证 catalog/ 下全部 markdown
    python3 tools/verify_links.py path/to/file.md      # 验证指定文件
    python3 tools/verify_links.py --urls urls.txt      # 验证纯 URL 列表（每行一个）

输出：每个链接的状态码、页面标题；末尾汇总。退出码 1 表示存在失败链接。
"""
import re
import sys
import gzip
import json
import argparse
import urllib.request
import urllib.error
from concurrent.futures import ThreadPoolExecutor

UA = ("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
      "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36")

URL_RE = re.compile(r"<(https?://[^>\s]+)>")
RAW_URL_RE = re.compile(r"https?://[^\s\)>\]\"']+")


def fetch(url, timeout=25):
    """返回 (code, title, final_url)。"""
    try:
        req = urllib.request.Request(
            url, headers={"User-Agent": UA, "Accept-Encoding": "gzip"})
        with urllib.request.urlopen(req, timeout=timeout) as r:
            code = r.getcode()
            final = r.geturl()
            raw = r.read()
            if r.headers.get("Content-Encoding") == "gzip":
                try:
                    raw = gzip.decompress(raw)
                except Exception:
                    pass
            html = raw.decode("utf-8", "ignore")
            m = (re.search(r"<title[^>]*>(.*?)</title>", html, re.S | re.I)
                 or re.search(r'property=["\']og:title["\'][^>]*content=["\']([^"\']+)', html, re.I))
            title = re.sub(r"\s+", " ", m.group(1)).strip()[:90] if m else ""
            return code, title, final
    except urllib.error.HTTPError as e:
        return e.code, "", ""
    except Exception as e:
        return 0, str(e)[:60], ""


def extract_urls(path):
    text = open(path, encoding="utf-8", errors="ignore").read()
    urls = URL_RE.findall(text) or RAW_URL_RE.findall(text)
    seen, out = set(), []
    for u in urls:
        u = u.rstrip(".,;")
        if u not in seen:
            seen.add(u)
            out.append(u)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("targets", nargs="*", help="要验证的 markdown 文件")
    ap.add_argument("--urls", help="纯 URL 列表文件")
    ap.add_argument("--workers", type=int, default=10)
    ap.add_argument("--json", help="把结果写入 JSON 文件")
    args = ap.parse_args()

    if args.urls:
        urls = [l.strip() for l in open(args.urls, encoding="utf-8") if l.strip().startswith("http")]
    else:
        targets = args.targets or ["catalog/books.md", "catalog/packages.md", "catalog/videos.md"]
        urls = []
        for t in targets:
            try:
                urls += extract_urls(t)
            except FileNotFoundError:
                print(f"[跳过] 文件不存在：{t}")
        urls = list(dict.fromkeys(urls))

    if not urls:
        print("没有找到要验证的链接。"); return 0

    print(f"验证 {len(urls)} 个链接 …\n")
    with ThreadPoolExecutor(max_workers=args.workers) as ex:
        results = list(ex.map(fetch, urls))

    rows, ok = [], 0
    for u, (code, title, final) in zip(urls, results):
        flag = "OK " if code == 200 else "FAIL"
        if code == 200:
            ok += 1
        print(f"[{flag}] {code:>3} {u}")
        if title:
            print(f"        └─ {title}")
        rows.append({"url": u, "code": code, "title": title, "final": final})

    print(f"\n通过 {ok} / {len(urls)}")
    if args.json:
        json.dump(rows, open(args.json, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
        print(f"明细已写入 {args.json}")
    return 0 if ok == len(urls) else 1


if __name__ == "__main__":
    sys.exit(main())

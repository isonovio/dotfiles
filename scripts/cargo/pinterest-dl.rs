#!/usr/bin/env -S cargo +nightly -Zscript
---
[package]
edition = "2021"

[dependencies]
reqwest = { version = "0.12", default-features = false, features = ["blocking", "rustls-tls"] }
regex = "1"
serde_json = "1"
chrono = "0.4"
---

use std::io::Write;
use std::process::ExitCode;
use std::time::Duration;

use regex::Regex;

fn die(msg: impl AsRef<str>) -> ExitCode {
    eprintln!("[ERROR] {}", msg.as_ref());
    ExitCode::FAILURE
}

fn unescape_json_string(raw: &str) -> Result<String, serde_json::Error> {
    serde_json::from_str(&format!("\"{raw}\""))
}

fn main() -> ExitCode {
    let args = std::env::args().collect::<Vec<String>>();
    if args.len() != 2 {
        eprintln!("Usage: pinterest-dl.rs <id>");
        return ExitCode::FAILURE;
    }
    let pin_id = &args[1];

    if pin_id.is_empty() || !pin_id.bytes().all(|b| b.is_ascii_digit()) {
        return die("Pin ID must contain only digits");
    }

    let page_url = format!("https://www.pinterest.com/pin/{pin_id}/");

    let client = match reqwest::blocking::Client::builder()
        .timeout(Duration::from_secs(30))
        .build()
    {
        Ok(c) => c,
        Err(e) => return die(e.to_string()),
    };

    let html = match client
        .get(&page_url)
        .header(
            "User-Agent",
            "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 \
             (KHTML, like Gecko) Chrome/124.0 Safari/537.36",
        )
        .header(
            "Accept",
            "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
        )
        .header("Accept-Language", "en-US,en;q=0.9")
        .send()
        .and_then(|r| r.error_for_status())
        .and_then(|r| r.text())
    {
        Ok(html) => html,
        Err(e) => return die(format!("HTTP error: {e}")),
    };

    // Example:
    // "images_orig":{"__typename":"ImageDetails","url":"https://i.pinimg.com/originals/...jpg"}
    let img_re = Regex::new(
        r#""images_orig"\s*:\s*\{\s*"__typename"\s*:\s*"ImageDetails"\s*,\s*"url"\s*:\s*"([^"]+)""#,
    )
    .unwrap();

    let Some(img_caps) = img_re.captures(&html) else {
        return die("Could not find images_orig URL");
    };

    let image_url = match unescape_json_string(&img_caps[1]) {
        Ok(u) => u,
        Err(e) => return die(e.to_string()),
    };

    // Example:
    // "createdAt":"Thu, 21 Aug 2025 03:59:12 +0000"
    let date_re = Regex::new(r#""createdAt"\s*:\s*"([^"]+)""#).unwrap();

    let Some(date_caps) = date_re.captures(&html) else {
        return die("Could not find createdAt date");
    };

    let created_at = match unescape_json_string(&date_caps[1]) {
        Ok(d) => d,
        Err(e) => return die(e.to_string()),
    };

    let dt = match chrono::DateTime::parse_from_rfc2822(&created_at) {
        Ok(dt) => dt,
        Err(e) => return die(e.to_string()),
    };
    let filename = dt.format("%Y-%m-%d--%H-%M-%S.jpg").to_string();

    let bytes = match client
        .get(&image_url)
        .header("User-Agent", "Mozilla/5.0")
        .header("Referer", &page_url)
        .send()
        .and_then(|r| r.error_for_status())
        .and_then(|r| r.bytes())
    {
        Ok(bytes) => bytes,
        Err(e) => return die(format!("HTTP error: {e}")),
    };

    let mut file = match std::fs::File::create(&filename) {
        Ok(f) => f,
        Err(e) => return die(e.to_string()),
    };
    if let Err(e) = file.write_all(&bytes) {
        return die(e.to_string());
    }

    println!("{filename}");
    ExitCode::SUCCESS
}

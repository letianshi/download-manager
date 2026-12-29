<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

**โปรแกรมจัดการดาวน์โหลดฟรีสำหรับ Mac**<br>บันทึกวิดีโอจากเว็บด้วยความคมชัดที่คุณเลือก และดาวน์โหลดไฟล์ใหญ่ต่อจากจุดที่ค้างไว้

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) ![Languages](https://img.shields.io/badge/languages-32-2e7d32) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[ใช้ทำอะไรได้บ้าง](#use) · [ติดตั้ง Mac Download Manager](#install) · [คุณสมบัติ](#features) · [ข้อจำกัด](#limits) · [เอกสาร](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · **ไทย** · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<img src="../images/demo-video-en.gif" width="900" alt="บันทึกวิดีโอที่กำลังดู">

<sub>บันทึกในแอปด้วยภาพยนตร์ตัวอย่าง ช่วงดาวน์โหลดเร่งความเร็วไว้</sub>

</div>

<a id="use"></a>

## ใช้ทำอะไรได้บ้าง

### บันทึกวิดีโอที่กำลังดู

เล่นวิดีโอ คลิกปุ่มบนโปรแกรมเล่น แล้วเลือกความคมชัด

### ดาวน์โหลดไฟล์ใหญ่ให้เสร็จโดยไม่ต้องเริ่มใหม่

Wi-Fi หลุดหรือ Mac หลับไป แอปจะทำต่อเอง คุณจะหยุดไว้ก่อนแล้วค่อยกลับมาก็ได้ ถ้าลิงก์หมดอายุ วางลิงก์ใหม่แล้วทำต่อจากจุดเดิม

<div align="center">

<img src="../images/demo-resume-en.gif" width="900" alt="ดาวน์โหลดไฟล์ใหญ่ให้เสร็จโดยไม่ต้องเริ่มใหม่">

</div>

### ไอเดียเพิ่มเติม

- **เก็บทุกอย่างในหน้าเว็บ** แสดงรายการรูปภาพ วิดีโอ และไฟล์ในหน้า ให้คุณเลือกเฉพาะที่ต้องการ
- **ติดตามพอดแคสต์ ช่อง หรือเพลย์ลิสต์** ติดตามครั้งเดียว ตอนใหม่จะดาวน์โหลดเองขณะที่แอปเปิดอยู่
- **ดาวน์โหลดตอนกลางคืน** จัดคิวไว้ทั้งหมดแล้วตั้งเวลาเริ่ม เมื่อเสร็จแล้วให้ Mac ปิดเครื่องได้
- **เก็บเฉพาะเสียงหรือฉากเดียว** บันทึกเป็น M4A หรือ MP3 ตัดคลิป และสร้างคำบรรยายจากเสียงพูด
- **เลือกไฟล์จาก GitHub, Hugging Face หรือ Google Drive** วางลิงก์แล้วเลือกไฟล์ที่ต้องการ
- **ใช้โทรศัพท์หรือผู้ช่วย AI** เพิ่มรายการดาวน์โหลดได้ทั้งสองทาง

<a id="install"></a>

## ติดตั้ง Mac Download Manager

ต้องใช้ Mac ที่มีชิป Apple (M1 ขึ้นไป) และ macOS 14 ขึ้นไป

### เทอร์มินัล

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

สคริปต์จะดาวน์โหลดเวอร์ชันล่าสุด ตรวจ SHA-256 แล้วติดตั้ง หากต้องการอัปเดต ให้ออกจากแอปแล้วรันบรรทัดเดิมอีกครั้ง วิธีนี้มักข้ามการตรวจแอปที่ดาวน์โหลดมาของ macOS จึงอ่าน [install.sh](../../install.sh) ก่อนได้

### ไฟล์ดิสก์อิมเมจ

1. [ไฟล์ดิสก์อิมเมจ (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. ลาก Mac Download Manager ไปยังโฟลเดอร์ “**แอปพลิเคชัน**”
3. เปิด Mac Download Manager จาก “**แอปพลิเคชัน**” macOS จะแจ้งว่าไม่สามารถตรวจสอบยืนยันผู้พัฒนาได้ ให้คลิก “**เสร็จสิ้น**”
4. เปิด “**การตั้งค่าระบบ**” → “**ความเป็นส่วนตัวและความปลอดภัย**” เลื่อนลงไปที่ Mac Download Manager แล้วคลิก “**ยืนยันจะเปิด**” ทำเพียงครั้งเดียว
5. เลือกภาษา แล้วอ่านและยอมรับข้อกำหนด

### เชื่อมต่อเบราว์เซอร์

ทำตามขั้นตอนใน Mac Download Manager เพื่อเชื่อมต่อ Chrome:

1. เปิด Chrome วาง chrome://extensions ในแถบที่อยู่ แล้วกด Return
2. เปิด “โหมดนักพัฒนาซอฟต์แวร์” ที่มุมขวาบนของหน้า และเปิดไว้ตลอด
3. ลากโฟลเดอร์ Mac Download Manager Extension จาก Finder ไปที่หน้านั้น

<a id="features"></a>

## คุณสมบัติ

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-th-dark.webp">
  <img src="images/main-th.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **เร็ว** แบ่งไฟล์ใหญ่เป็นหลายส่วน ใช้ได้สูงสุด 32 การเชื่อมต่อต่อไฟล์
- **ดาวน์โหลด:** หลายที่อยู่ต่อหนึ่งไฟล์ คิวและตัวตั้งเวลา ลิงก์เป็นชุดและลิงก์มีหมายเลข Metalink, BitTorrent และลิงก์ magnet ตรวจ MD5 และ SHA
- **แหล่งไฟล์:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, ตัวเก็บเว็บไซต์ และปลั๊กอิน
- **วิดีโอและเสียง:** อัดไลฟ์ HLS ตัดคลิป คำบรรยาย เพลย์ลิสต์ M4A และ MP3 บีบอัด HEVC, GIF และสร้างคำบรรยายจากเสียงพูดบน Mac (macOS 26 ขึ้นไป)
- **จัดระเบียบและอัตโนมัติ:** หมวดหมู่ ตั้งชื่ออัตโนมัติ กฎของเว็บไซต์ แตกไฟล์ หาไฟล์ซ้ำ การติดตาม จำกัดความเร็วตามเวลา คำสั่งลัด และสำรองการตั้งค่า
- **ควบคุม:** โทรศัพท์ บรรทัดคำสั่ง ผู้ช่วย AI (MCP) และสคริปต์ aria2 ทั้งหมดปิดไว้ตั้งแต่แรก
- **เป็นส่วนตัว** ไม่ต้องมีบัญชี ไม่มีโฆษณา ไม่เก็บข้อมูลการใช้งาน ส่วนขยายไม่อ่านคุกกี้

<a id="limits"></a>

## ข้อจำกัด

- ไม่รองรับเนื้อหาที่มี DRM เช่น Netflix และ Spotify แอปไม่หลีกเลี่ยงการจ่ายเงิน การลงชื่อเข้า หรือการยืนยันว่าเป็นมนุษย์
- เว็บไซต์เปลี่ยนบ่อย จึงใช้ไม่ได้ทุกเว็บ ตอนนี้ทดสอบแอปบน Mac เพียงเครื่องเดียว และคำแปลยังไม่ได้ให้เจ้าของภาษาตรวจ

<a id="documentation"></a>

## เอกสาร

คู่มือโดยละเอียดมีภาษาอังกฤษและภาษาจีน:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## สัญญาอนุญาต

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

ใช้ฟรีเฉพาะที่ไม่ใช่เชิงพาณิชย์ ห้ามขาย เก็บเงินค่าเข้าใช้ หรือใส่ในผลิตภัณฑ์ที่ขาย เมื่อแจกจ่ายต่อให้คง Required Notice ใน LICENSE ไว้

ดาวน์โหลดเฉพาะเนื้อหาที่เป็นของคุณหรือที่ได้รับอนุญาต ซอฟต์แวร์ให้ใช้ตามสภาพ ไม่มีการรับประกัน โครงการนี้ไม่เกี่ยวข้องกับ Apple Inc. ส่วน Mac และ macOS เป็นเครื่องหมายการค้าของ Apple Inc.

[ข้อกำหนดการใช้งาน](../legal/TERMS.th.md) · [นโยบายความเป็นส่วนตัว](../legal/PRIVACY.th.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)

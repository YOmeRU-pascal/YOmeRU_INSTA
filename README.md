<div align="center">

# YOmeRU_INSTA

**iOS'ta Instagram için zengin özellikler sunan, Türkçe bir eklenti**<br>
*A feature-rich Instagram tweak for iOS, in Turkish*

![Version](https://img.shields.io/badge/version-1.3.1-0098fe)
![Instagram](https://img.shields.io/badge/Instagram-460.0.0-e4405f)
![iOS](https://img.shields.io/badge/iOS-16.5%2B-black)
![Rootless](https://img.shields.io/badge/jailbreak-rootless-6e56cf)
[![License](https://img.shields.io/badge/license-GPL--3.0-green)](LICENSE)

[Türkçe](#türkçe) · [English](#english) · [Bağış / Donate](https://buymeacoffee.com/yomeru)

</div>

> [!NOTE]
> Bu proje, [SoCuul/SCInsta](https://github.com/SoCuul/SCInsta) projesinin değiştirilmiş bir sürümüdür (Aralık 2026).<br>
> This is a modified version of [SoCuul/SCInsta](https://github.com/SoCuul/SCInsta) (December 2026).

---

# Türkçe

## Neler değişti?

- Instagram **v460.0.0** için güncellendi: adı veya yeri değişen sınıf ve metotlar yenilendi.
- Ayar menüsü, açıklamalar ve uyarılar Türkçeye çevrildi.

### v1.3.1 ile düzeltilenler

- Reels'teki müzikli fotoğraflar indirilirken uygulamanın çökmesi
- Hikaye videoları indirilirken (kendi hikayeleriniz dahil) uygulamanın çökmesi

### v1.3.0 ile gelen özellikler

- **Video kalitesi seçimi:** Reels, gönderi ve hikaye videolarını indirirken bütün kaliteler çözünürlük, bit hızı ve biçimle listelenir. İsterseniz otomatik kalite de seçebilirsiniz.
- **Doğrudan galeriye kaydetme:** İndirilen fotoğraf ve videolar Fotoğraflar uygulamasına kaydedilir.
- **Hikayelere "Görüldü At":** Hikaye görüldü bilgisi gizliyken göz düğmesi yalnızca açık olan hikayeye görüldü gönderir.
- **Silinen mesajları saklama:** Karşı tarafın geri çektiği mesajlar sohbette kalır ve küçük bir simgeyle işaretlenir.
- **Sade DM üst çubuğu:** Blend ve arama düğmelerinin yanında tek, küçük bir "görüldü" düğmesi bulunur.
- **Yorum araçları:** Yorumları kopyalayabilir, yorumlardaki GIF ve fotoğrafları indirebilirsiniz.
- **Blend ziyaretini gizleme:** Blend'i açtığınızda sohbete bildirim gönderilmez.
- **Yeni ayar başlığı:** Ayarlar ekranında el yazısı görünümlü, renk geçişli başlık.

## Gereksinimler

- iOS 16.5 veya üzeri
- Rootless jailbreak
- Instagram v460.0.0 (diğer sürümlerde bazı özellikler çalışmayabilir)

## Kurulum

1. [Releases](https://github.com/YOmeRU-pascal/YOmeRU_INSTA/releases) sayfasından `.deb` dosyasını indirin. Dosya yoksa [kaynaktan derleyin](#kaynaktan-derleme).
2. Dosyayı Sileo veya Zebra gibi bir paket yöneticisiyle açıp kurun.
3. Instagram'ı tamamen kapatıp yeniden açın.

> [!IMPORTANT]
> Paket kimliği SCInsta ile aynıdır (`com.socuul.scinsta`). SCInsta kuruluysa bu paket onun yerine geçer.

## Ayarları açma

Profil sayfanızda sağ üstteki **üç çizgiye (☰) basılı tutun**.

## Özellikler

| Bölüm | Öne çıkanlar |
|:--|:--|
| **Genel** | Reklamları ve Meta AI'ı gizleme, açıklama ve yorum kopyalama, son aramaları kaydetmeme, ayrıntılı renk seçici, özel not temaları |
| **Akış** | Hikaye çubuğunu, önerilen gönderileri, hesapları ve Reels videolarını gizleme, otomatik oynatmayı kapatma |
| **Reels** | Dokunma kontrolü, ilerleme çubuğu, kaydırma sınırı, üst çubuğu gizleme |
| **Kaydetme** | Gönderi, Reels, hikaye, profil fotoğrafı ile yorumlardaki GIF ve fotoğrafları indirme, doğrudan galeriye kaydetme, çözünürlük ve bit hızıyla video kalitesi seçimi |
| **Hikayeler ve mesajlar** | Karşı tarafın geri çektiği mesajları küçük bir simgeyle işaretleyerek saklama, Blend ziyaret bildirimini gizleme, elle görüldü işaretleme, yazıyor bilgisini gizleme, görsel mesajları sınırsız oynatma, hikaye görüldü bilgisini gizleme ve istenen hikayeye elle "Görüldü At" |
| **Gezinme** | Simge sırası, sekmeler arasında kaydırma, sekmeleri gizleme |
| **İşlem onayları** | Beğeni, takip, arama, yorum, sesli mesaj ve daha fazlası için onay penceresi |

## Bilinen eksikler

Aşağıdakiler menüde görünse de Instagram v460'ta çalışmaz veya kısmen çalışır:

- Silinen mesajları saklama: uygulama kapalıyken geri çekilen mesajlar kurtarılamaz, sohbet sunucudan baştan yüklenirse saklananlar kaybolabilir. Uçtan uca şifreli sohbetler desteklenmez
- Video kalitesi: bütün kaliteler listelenir, ancak VP9 ve AV1 olanlar iOS tarafından işlenemeyebilir. Bu durumda standart kalite indirilir
- Hikayelere "Görüldü At": isteği Instagram'ın kendi yükleme kuyruğu gönderir, sunucunun kabul ettiği ayrıca doğrulanmaz
- Reels yenileme onayı ve kaydırma sınırının yenilemeyi engelleyen kısmı
- Liquid Glass ayarları ve Instants ayarının bir kısmı
- Meta AI'ın bazı düğmelerini gizleme
- Bazı özellikler Instagram'ın İngilizce başlıklarını arar, bu yüzden Instagram başka bir dildeyken etkisiz kalabilir

## Kaynaktan derleme

[Theos](https://theos.dev/docs/installation) kurulu bir macOS, Linux veya WSL2 ortamı gerekir.

1. [iOS SDK arşivinden](https://github.com/xybp888/iOS-SDKs) `iPhoneOS16.5.sdk` klasörünü `$THEOS/sdks` içine kopyalayın.
2. Projeyi indirip derleyin:

```sh
git clone --recurse-submodules https://github.com/YOmeRU-pascal/YOmeRU_INSTA.git
cd YOmeRU_INSTA
make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless
```

Paket `packages/` klasöründe oluşur. WSL2'de proje `/mnt/c` altındaysa komuta `THEOS_STAGING_DIR=/tmp/scinsta-stage` ekleyin.

---

# English

## What changed?

- Updated for Instagram **v460.0.0**: renamed or moved classes and methods were replaced.
- The settings menu, descriptions and alerts were translated into Turkish.

### Fixed in v1.3.1

- The app crashing when downloading photos with music in reels
- The app crashing when downloading story videos, including your own

### Features added by v1.3.0

- **Video quality menu:** every quality of reels, posts and stories is listed with its resolution, bitrate and format. You can also pick an automatic quality.
- **Save straight to Photos:** downloaded photos and videos go to the Photos app.
- **Manual story seen receipt:** while story receipts are hidden, the eye button sends one for the story on screen only.
- **Kept deleted messages:** messages unsent by others stay in the chat, marked with a small icon.
- **Clean DM bar:** a single small "seen" button next to the Blend and call buttons.
- **Comment tools:** copy comments, and download the GIFs and photos in them.
- **Hidden Blend visits:** opening a Blend doesn't notify the chat.
- **New settings title:** a handwritten title with a color gradient.

## Requirements

- iOS 16.5 or later
- A rootless jailbreak
- Instagram v460.0.0 (some features may not work on other versions)

## Installation

1. Download the `.deb` file from the [Releases](https://github.com/YOmeRU-pascal/YOmeRU_INSTA/releases) page. If there isn't one yet, [build it from source](#building-from-source).
2. Open it with a package manager such as Sileo or Zebra and install it.
3. Fully close Instagram, then open it again.

> [!IMPORTANT]
> The package identifier is the same as SCInsta's (`com.socuul.scinsta`). If SCInsta is installed, this package replaces it.

## Opening the settings

On your profile page, **hold down the three lines (☰)** at the top right.

## Features

| Section | Highlights |
|:--|:--|
| **General** | Hide ads and Meta AI, copy descriptions and comments, don't save recent searches, detailed color picker, custom note themes |
| **Feed** | Hide the stories tray and suggested posts, accounts and reels, disable autoplay |
| **Reels** | Tap controls, progress bar, scrolling limit, hide the header |
| **Saving** | Download posts, reels, stories, profile pictures, and GIFs and photos in comments, save straight to Photos, choose the video quality by resolution and bitrate |
| **Stories and messages** | Keep messages unsent by others, marked with a small icon, hide Blend visits, mark messages as seen manually, hide typing status, unlimited replay of visual messages, hide story seen receipts and send one manually for a single story |
| **Navigation** | Icon order, swipe between tabs, hide tabs |
| **Confirm actions** | Confirmation alerts for likes, follows, calls, comments, voice messages and more |

## Known limitations

These appear in the menu, but don't work or only partly work on Instagram v460:

- Keeping deleted messages: messages unsent while the app is closed can't be recovered, and kept ones may disappear if the chat is fully reloaded from the server. End-to-end encrypted chats aren't supported
- Video quality: every quality is listed, but iOS may be unable to process the VP9 and AV1 ones. The standard quality is downloaded in that case
- Manual story seen receipt: it is sent by Instagram's own upload queue, and the server's answer isn't checked
- Reels refresh confirmation, and the part of the scrolling limit that blocks refreshing
- Liquid Glass options, and part of the Instants option
- Hiding some Meta AI buttons
- Some features look for Instagram's English headings, so they may have no effect when Instagram is in another language

## Building from source

You need macOS, Linux or WSL2 with [Theos](https://theos.dev/docs/installation) installed.

1. Copy the `iPhoneOS16.5.sdk` folder from the [iOS SDK archive](https://github.com/xybp888/iOS-SDKs) into `$THEOS/sdks`.
2. Clone and build the project:

```sh
git clone --recurse-submodules https://github.com/YOmeRU-pascal/YOmeRU_INSTA.git
cd YOmeRU_INSTA
make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless
```

The package is created in the `packages/` folder. On WSL2, if the project is under `/mnt/c`, add `THEOS_STAGING_DIR=/tmp/scinsta-stage` to the command.

---

## Emeği geçenler / Credits

- **[SoCuul](https://github.com/SoCuul)**: SCInsta'nın geliştiricisi / developer of SCInsta
- **[BandarHL](https://github.com/BandarHL)**: SCInsta'nın temel aldığı BHInstagram'ın geliştiricisi / creator of BHInstagram, which SCInsta is based on
- **[YOmeRU](https://github.com/YOmeRU-pascal)**: Türkçe çeviri ve v460 uyarlaması / Turkish translation and v460 adaptation

## Lisans / License

[GPL-3.0](LICENSE). Instagram veya Meta ile bağlantılı değildir. / Not affiliated with Instagram or Meta.

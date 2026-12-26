#import "TweakSettings.h"

@implementation SCITweakSettings

// MARK: - Sections

///
/// This returns an array of sections, with each section consisting of a dictionary
///
/// `"title"`: The section title (leave blank for no title)
///
/// `"rows"`: An array of **SCISetting** classes, potentially containing a "navigationCellWithTitle" initializer to allow for nested setting pages.
///
/// `"footer`: The section footer (leave blank for no footer)

+ (NSArray *)sections {
    return @[
        @{
            @"header": @"",
            @"rows": @[
                [SCISetting linkCellWithTitle:@"Bağış yap" subtitle:@"YOmeRU_INSTA'yı desteklemek için bağış yapabilirsiniz!" icon:[SCISymbol symbolWithName:@"heart.circle.fill" color:[UIColor systemPinkColor] size:20.0] url:@"https://buymeacoffee.com/yomeru"]
            ]
        },
        @{
            @"header": @"",
            @"rows": @[
                [SCISetting navigationCellWithTitle:@"Genel"
                                           subtitle:@""
                                               icon:[SCISymbol symbolWithName:@"gear"]
                                        navSections:@[@{
                                            @"header": @"",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"Reklamları gizle" subtitle:@"Instagram uygulamasındaki tüm reklamları kaldırır" defaultsKey:@"hide_ads"],
                                                [SCISetting switchCellWithTitle:@"Meta AI'ı gizle" subtitle:@"Uygulamadaki Meta AI düğmelerini ve özelliklerini gizler" defaultsKey:@"hide_meta_ai"],
                                                [SCISetting switchCellWithTitle:@"Açıklamayı kopyala" subtitle:@"Açıklama metnine uzun basarak kopyalamanızı sağlar" defaultsKey:@"copy_description"],
                                                [SCISetting switchCellWithTitle:@"Yorum kopyalama" subtitle:@"Yoruma uzun basınca açılan menüye \"Yorumu Kopyala\" düğmesi ekler" defaultsKey:@"copy_comment"],
                                                [SCISetting switchCellWithTitle:@"Son aramaları kaydetme" subtitle:@"Arama çubukları son aramalarınızı artık kaydetmez" defaultsKey:@"no_recent_searches"],
                                                [SCISetting switchCellWithTitle:@"Ayrıntılı renk seçiciyi kullan" subtitle:@"Metin rengini daha hassas ayarlamak için hikayelerdeki damlalık aracına uzun basın" defaultsKey:@"detailed_color_picker"],
                                                [SCISetting switchCellWithTitle:@"Liquid Glass düğmelerini etkinleştir" subtitle:@"Uygulamadaki deneysel Liquid Glass düğmelerini açar" defaultsKey:@"liquid_glass_buttons" requiresRestart:YES],
                                                [SCISetting switchCellWithTitle:@"Liquid Glass yüzeylerini etkinleştir" subtitle:@"Menüler gibi diğer öğelerde Liquid Glass görünümünü açar" defaultsKey:@"liquid_glass_surfaces" requiresRestart:YES],
                                                [SCISetting switchCellWithTitle:@"Genç hesabı uygulama simgelerini etkinleştir" subtitle:@"Açıkken Instagram logosuna basılı tutarak uygulama simgesini değiştirebilirsiniz" defaultsKey:@"teen_app_icons" requiresRestart:YES]
                                            ]
                                        },
                                        @{
                                            @"header": @"Notlar",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"Notlar bölümünü gizle" subtitle:@"DM gelen kutusundaki notlar bölümünü gizler" defaultsKey:@"hide_notes_tray"],
                                                [SCISetting switchCellWithTitle:@"Arkadaş haritasını gizle" subtitle:@"Notlar bölümündeki arkadaş haritası simgesini gizler" defaultsKey:@"hide_friends_map"],
                                                [SCISetting switchCellWithTitle:@"Not temalarını etkinleştir" subtitle:@"Not teması seçicisini kullanmanızı sağlar" defaultsKey:@"enable_notes_customization"],
                                                [SCISetting switchCellWithTitle:@"Özel not temaları" subtitle:@"Özel emoji, arka plan rengi ve metin rengi belirlemenizi sağlar" defaultsKey:@"custom_note_themes"],
                                            ]
                                        },
                                        @{
                                            @"header": @"Odaklanma",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"Önerilen kullanıcıları gizle" subtitle:@"Akış dışındaki tüm takip önerilerini gizler" defaultsKey:@"no_suggested_users"],
                                                [SCISetting switchCellWithTitle:@"Önerilen sohbetleri gizle" subtitle:@"Direkt mesajlarda önerilen yayın kanallarını gizler" defaultsKey:@"no_suggested_chats"],
                                                [SCISetting switchCellWithTitle:@"Keşfet gönderilerini gizle" subtitle:@"Keşfet/arama sekmesindeki önerilen gönderi ızgarasını gizler" defaultsKey:@"hide_explore_grid"],
                                                [SCISetting switchCellWithTitle:@"Popüler aramaları gizle" subtitle:@"Keşfet arama çubuğunun altındaki popüler aramaları gizler" defaultsKey:@"hide_trending_searches"],
                                            ]
                                        }]
                ],
                [SCISetting navigationCellWithTitle:@"Akış"
                                           subtitle:@""
                                               icon:[SCISymbol symbolWithName:@"rectangle.stack"]
                                        navSections:@[@{
                                            @"header": @"",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"Hikaye çubuğunu gizle" subtitle:@"Akışın üstündeki ve içindeki hikaye çubuğunu gizler" defaultsKey:@"hide_stories_tray"],
                                                [SCISetting switchCellWithTitle:@"Tüm akışı gizle" subtitle:@"Gönderiler dahil ana sayfa akışındaki tüm içeriği kaldırır" defaultsKey:@"hide_entire_feed"],
                                                [SCISetting switchCellWithTitle:@"Önerilen gönderileri gizle" subtitle:@"Önerilen gönderileri akışınızdan kaldırır" defaultsKey:@"no_suggested_post"],
                                                [SCISetting switchCellWithTitle:@"Önerilen hesapları gizle" subtitle:@"Takip etmeniz için önerilen hesapları gizler" defaultsKey:@"no_suggested_account"],
                                                [SCISetting switchCellWithTitle:@"Önerilen Reels videolarını gizle" subtitle:@"İzlemeniz için önerilen Reels videolarını gizler" defaultsKey:@"no_suggested_reels"],
                                                [SCISetting switchCellWithTitle:@"Önerilen Threads gönderilerini gizle" subtitle:@"Threads'ten önerilen gönderileri gizler" defaultsKey:@"no_suggested_threads"],
                                                [SCISetting switchCellWithTitle:@"Videoları otomatik oynatma" subtitle:@"Akışınızdaki videoların kendiliğinden oynatılmasını engeller" defaultsKey:@"disable_feed_autoplay"]
                                            ]
                                        }]
                ],
                [SCISetting navigationCellWithTitle:@"Reels"
                                           subtitle:@""
                                               icon:[SCISymbol symbolWithName:@"film.stack"]
                                        navSections:@[@{
                                            @"header": @"",
                                            @"rows": @[
                                                [SCISetting menuCellWithTitle:@"Dokunma kontrolü" subtitle:@"Reels videosuna dokunduğunuzda ne olacağını belirler" menu:[self menus][@"reels_tap_control"]],
                                                [SCISetting switchCellWithTitle:@"İlerleme çubuğunu her zaman göster" subtitle:@"İlerleme çubuğunu tüm Reels videolarında gösterir" defaultsKey:@"reels_show_scrubber"],
                                                [SCISetting switchCellWithTitle:@"Reels sesinin otomatik açılmasını engelle" subtitle:@"Ses veya sessiz tuşuna basıldığında Reels sesinin açılmasını engeller" defaultsKey:@"disable_auto_unmuting_reels" requiresRestart:YES],
                                                [SCISetting switchCellWithTitle:@"Reels yenilemesi için onay iste" subtitle:@"Reels akışını yenilediğinizde onay penceresi gösterir" defaultsKey:@"refresh_reel_confirm"],
                                            ]
                                        },
                                        @{
                                            @"header": @"Gizleme",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"Reels üst çubuğunu gizle" subtitle:@"Reels izlerken üstteki gezinme çubuğunu gizler" defaultsKey:@"hide_reels_header"],
                                                [SCISetting switchCellWithTitle:@"Reels Blend düğmesini gizle" subtitle:@"DM'lerdeki Reels Blend açma düğmesini gizler" defaultsKey:@"hide_reels_blend"]
                                            ]
                                        },
                                        @{
                                            @"header": @"Sınırlar",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"Reels kaydırmayı kapat" subtitle:@"Reels'te sonraki videoya kaydırılmasını engeller" defaultsKey:@"disable_scrolling_reels" requiresRestart:YES],
                                                [SCISetting switchCellWithTitle:@"Sonsuz kaydırmayı önle" subtitle:@"Kaydırılabilecek Reels sayısını sınırlar ve yenilemeyi engeller" defaultsKey:@"prevent_doom_scrolling"],
                                                [SCISetting stepperCellWithTitle:@"Kaydırma sınırı" subtitle:@"Yalnızca %@ %@ yüklenir" defaultsKey:@"doom_scrolling_reel_count" min:1 max:100 step:1 label:@"Reels videosu" singularLabel:@"Reels videosu"]
                                            ]
                                        }]
                ],
                [SCISetting navigationCellWithTitle:@"Kaydetme"
                                           subtitle:@""
                                               icon:[SCISymbol symbolWithName:@"tray.and.arrow.down"]
                                        navSections:@[@{
                                            @"header": @"",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"Akış gönderilerini indir" subtitle:@"Ana sayfadaki gönderileri indirmek için parmaklarınızla uzun basın" defaultsKey:@"dw_feed_posts"],
                                                [SCISetting switchCellWithTitle:@"Reels videolarını indir" subtitle:@"İndirmek için Reels videosuna parmaklarınızla uzun basın" defaultsKey:@"dw_reels"],
                                                [SCISetting switchCellWithTitle:@"Hikayeleri indir" subtitle:@"İndirmek için hikayeyi izlerken parmaklarınızla uzun basın" defaultsKey:@"dw_story"],
                                                [SCISetting switchCellWithTitle:@"Yorumlardaki GIF ve fotoğrafları indir" subtitle:@"Yoruma uzun basınca açılan menüye indirme düğmesi ekler" defaultsKey:@"dw_comment_media"],
                                                [SCISetting switchCellWithTitle:@"Profil fotoğrafını kaydet" subtitle:@"Bir profildeki fotoğrafa dokunup büyütün, ardından indirmek için basılı tutun" defaultsKey:@"save_profile"]
                                            ]
                                        },
                                        @{
                                            @"header": @"Kayıt yeri ve kalite",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"Doğrudan galeriye kaydet" subtitle:@"İndirilenleri paylaşım menüsünü açmadan Fotoğraflar uygulamasına kaydeder" defaultsKey:@"save_to_gallery"],
                                                [SCISetting menuCellWithTitle:@"Varsayılan İndirme Kalitesi" subtitle:@"Gönderi, Reels ve hikaye videolarının kalitesini belirler" menu:[self menus][@"dw_video_quality"]]
                                            ]
                                        },
                                        @{
                                            @"header": @"Hareketleri özelleştir",
                                            @"rows": @[
                                                [SCISetting stepperCellWithTitle:@"Uzun basma için parmak sayısı" subtitle:@"%@ %@ ile indirir" defaultsKey:@"dw_finger_count" min:1 max:5 step:1 label:@"parmak" singularLabel:@"parmak"],
                                                [SCISetting stepperCellWithTitle:@"Uzun basma süresi" subtitle:@"%@ %@ basılı tutun" defaultsKey:@"dw_finger_duration" min:0 max:10 step:0.25 label:@"saniye" singularLabel:@"saniye"]
                                            ]
                                        }]
                ],
                [SCISetting navigationCellWithTitle:@"Hikayeler ve mesajlar"
                                           subtitle:@""
                                               icon:[SCISymbol symbolWithName:@"rectangle.portrait.on.rectangle.portrait.angled"]
                                        navSections:@[@{
                                            @"header": @"Mesajlar",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"Silinen mesajları sakla" subtitle:@"Karşı tarafın geri çektiği mesajları sohbette tutar ve \"Silindi\" olarak işaretler" defaultsKey:@"keep_deleted_message"],
                                                [SCISetting switchCellWithTitle:@"Derlemen (Blend) ziyaret bildirimini gizle" subtitle:@"Blend'i açtığınızda sohbete ziyaret bildirimi gönderilmesini engeller" defaultsKey:@"hide_blend_visit"],
                                                [SCISetting switchCellWithTitle:@"Mesajları elle görüldü olarak işaretle" subtitle:@"DM sohbetlerine mesajları görüldü olarak işaretleyen bir düğme ekler" defaultsKey:@"remove_lastseen"],
                                                [SCISetting switchCellWithTitle:@"Yazıyor bilgisini gizle" subtitle:@"DM'de yazarken karşı tarafın yazdığınızı görmesini engeller" defaultsKey:@"disable_typing_status"],
                                            ]
                                        },
                                        @{
                                            @"header": @"Görsel mesajlar ve hikayeler",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"Görsel mesajları sınırsız oynat" subtitle:@"DM'deki normal ve tek seferlik görsel mesajları sınırsız kez oynatır; ayar açıkken görüntülendi bilgisi gönderilmez" defaultsKey:@"unlimited_replay"],
                                                [SCISetting switchCellWithTitle:@"Tek seferlik görüntüleme sınırını kaldır" subtitle:@"Tek seferlik mesajları normal görsel mesajlar gibi tekrar oynatılabilir ve duraklatılabilir yapar" defaultsKey:@"disable_view_once_limitations"],
                                                [SCISetting switchCellWithTitle:@"Ekran görüntüsü algılamayı kapat" subtitle:@"DM'deki görsel mesajlarda ekran görüntüsü engellerini kaldırır" defaultsKey:@"remove_screenshot_alert"],
                                                [SCISetting switchCellWithTitle:@"Hikaye görüldü bilgisini gizle" subtitle:@"Hikayesini izlediğiniz kişilerin bunu görmesini engeller. Göz düğmesiyle yalnızca açık olan hikayeye görüldü atabilirsiniz" defaultsKey:@"no_seen_receipt"],
                                                [SCISetting switchCellWithTitle:@"Instants oluşturmayı kapat" subtitle:@"Instants oluşturma ve gönderme özelliğini gizler" defaultsKey:@"disable_instants_creation" requiresRestart:YES]
                                            ]
                                        }]
                ],
                [SCISetting navigationCellWithTitle:@"Gezinme"
                                           subtitle:@""
                                               icon:[SCISymbol symbolWithName:@"hand.draw.fill"]
                                        navSections:@[@{
                                            @"header": @"",
                                            @"rows": @[
                                                [SCISetting menuCellWithTitle:@"Simge sırası" subtitle:@"Alt gezinme çubuğundaki simgelerin sırasını belirler" menu:[self menus][@"nav_icon_ordering"]],
                                                [SCISetting menuCellWithTitle:@"Sekmeler arasında kaydırma" subtitle:@"Gezinme çubuğu sekmeleri arasında kaydırarak geçmenizi sağlar" menu:[self menus][@"swipe_nav_tabs"]],
                                            ]
                                        },
                                        @{
                                            @"header": @"Sekmeleri gizleme",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"Ana sayfa sekmesini gizle" subtitle:@"Alt gezinme çubuğundaki ana sayfa sekmesini gizler" defaultsKey:@"hide_feed_tab" requiresRestart:YES],
                                                [SCISetting switchCellWithTitle:@"Keşfet sekmesini gizle" subtitle:@"Alt gezinme çubuğundaki keşfet/arama sekmesini gizler" defaultsKey:@"hide_explore_tab" requiresRestart:YES],
                                                [SCISetting switchCellWithTitle:@"Reels sekmesini gizle" subtitle:@"Alt gezinme çubuğundaki Reels sekmesini gizler" defaultsKey:@"hide_reels_tab" requiresRestart:YES],
                                                [SCISetting switchCellWithTitle:@"Oluştur sekmesini gizle" subtitle:@"Alt gezinme çubuğundaki oluştur sekmesini gizler" defaultsKey:@"hide_create_tab" requiresRestart:YES]
                                            ]
                                        }]
                ],
                [SCISetting navigationCellWithTitle:@"İşlem onayları"
                                           subtitle:@""
                                               icon:[SCISymbol symbolWithName:@"checkmark"]
                                        navSections:@[@{
                                            @"header": @"",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"Beğeni onayı: Gönderiler/Hikayeler" subtitle:@"Gönderi veya hikayelerde beğen düğmesine dokunduğunuzda onay ister" defaultsKey:@"like_confirm"],
                                                [SCISetting switchCellWithTitle:@"Beğeni onayı: Reels" subtitle:@"Reels'te beğen düğmesine dokunduğunuzda onay ister" defaultsKey:@"like_confirm_reels"]
                                            ]
                                        },
                                        @{
                                            @"header": @"",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"Takip onayı" subtitle:@"Takip et düğmesine dokunduğunuzda onay ister" defaultsKey:@"follow_confirm"],
                                                [SCISetting switchCellWithTitle:@"Yeniden paylaşım onayı" subtitle:@"Yeniden paylaş düğmesine dokunduğunuzda onay ister" defaultsKey:@"repost_confirm"],
                                                [SCISetting switchCellWithTitle:@"Arama onayı" subtitle:@"Sesli veya görüntülü arama düğmesine dokunduğunuzda, aramadan önce onay ister" defaultsKey:@"call_confirm"],
                                                [SCISetting switchCellWithTitle:@"Sesli mesaj onayı" subtitle:@"Sesli mesaj göndermeden önce onay ister" defaultsKey:@"voice_message_confirm"],
                                                [SCISetting switchCellWithTitle:@"Takip isteği onayı" subtitle:@"Bir takip isteğini kabul ederken veya reddederken onay ister" defaultsKey:@"follow_request_confirm"],
                                                [SCISetting switchCellWithTitle:@"Kaybolan mesaj modu onayı" subtitle:@"Kaybolan mesajları açıp kapatmadan önce onay ister" defaultsKey:@"shh_mode_confirm"],
                                                [SCISetting switchCellWithTitle:@"Yorum onayı" subtitle:@"Yorum paylaş düğmesine dokunduğunuzda onay ister" defaultsKey:@"post_comment_confirm"],
                                                [SCISetting switchCellWithTitle:@"Tema değiştirme onayı" subtitle:@"Sohbet temasını değiştirirken onay ister" defaultsKey:@"change_direct_theme_confirm"],
                                                [SCISetting switchCellWithTitle:@"Çıkartma etkileşimi onayı" subtitle:@"Birinin hikayesindeki çıkartmaya dokunduğunuzda onay ister" defaultsKey:@"sticker_interact_confirm"]
                                            ]
                                        }]
                ]
            ]
        },
        @{
            @"header": @"",
            @"rows": @[
                // [SCISetting navigationCellWithTitle:@"Experimental"
                //                            subtitle:@""
                //                                icon:[SCISymbol symbolWithName:@"testtube.2"]
                //                         navSections:@[@{
                //                             @"header": @"Warning",
                //                             @"footer": @"These features are unstable and cause the Instagram app to crash unexpectedly.\n\nUse at your own risk!"
                //                         },
                //                         @{
                //                             @"header": @"",
                //                             @"rows": @[

                //                             ]
                //                         }
                //                         ]
                // ],
                [SCISetting navigationCellWithTitle:@"Hata ayıklama"
                                           subtitle:@""
                                               icon:[SCISymbol symbolWithName:@"ladybug"]
                                        navSections:@[@{
                                            @"header": @"FLEX",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"FLEX hareketini etkinleştir" subtitle:@"Ekrana 5 parmakla basılı tutarak FLEX gezginini açmanızı sağlar" defaultsKey:@"flex_instagram"],
                                                [SCISetting switchCellWithTitle:@"Uygulama başlatılınca FLEX'i aç" subtitle:@"Uygulama başlatıldığında FLEX gezginini otomatik açar" defaultsKey:@"flex_app_launch"],
                                                [SCISetting switchCellWithTitle:@"Uygulama öne gelince FLEX'i aç" subtitle:@"Uygulama öne geldiğinde FLEX gezginini otomatik açar" defaultsKey:@"flex_app_start"]
                                            ]
                                        },
                                        @{
                                            @"header": @"YOmeRU_INSTA",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"Ayarlara hızlı erişimi etkinleştir" subtitle:@"Ana sayfa sekmesine basılı tutarak YOmeRU_INSTA ayarlarını açmanızı sağlar" defaultsKey:@"settings_shortcut" requiresRestart:YES],
                                                [SCISetting switchCellWithTitle:@"Uygulama başlatılınca ayarları göster" subtitle:@"Uygulama başlatıldığında YOmeRU_INSTA ayarlarını otomatik açar" defaultsKey:@"tweak_settings_app_launch"],
                                                [SCISetting buttonCellWithTitle:@"İlk kurulum durumunu sıfırla"
                                                                           subtitle:@""
                                                                               icon:nil
                                                                             action:^(void) { [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"SCInstaFirstRun"]; [SCIUtils showRestartConfirmation];}
                                                ],
                                            ]
                                        },
                                        @{
                                            @"header": @"Instagram",
                                            @"rows": @[
                                                [SCISetting switchCellWithTitle:@"Güvenli modu kapat" subtitle:@"Art arda çökmelerden sonra Instagram'ın ayarları sıfırlamasını engeller (risk size aittir)" defaultsKey:@"disable_safe_mode"]
                                            ]
                                        },
                                        @{
                                            @"header": @"_ Example",
                                            @"rows": @[
                                                [SCISetting staticCellWithTitle:@"Sabit hücre" subtitle:@"" icon:[SCISymbol symbolWithName:@"tablecells"]],
                                                [SCISetting switchCellWithTitle:@"Anahtar hücresi" subtitle:@"Anahtara dokunun" defaultsKey:@"test_switch_cell"],
                                                [SCISetting switchCellWithTitle:@"Anahtar hücresi (Yeniden başlatma)" subtitle:@"Anahtara dokunun" defaultsKey:@"test_switch_cell_restart" requiresRestart:YES],
                                                [SCISetting stepperCellWithTitle:@"Sayaç hücresi" subtitle:@"Bakiyem: %@%@" defaultsKey:@"test_stepper_cell" min:-10 max:1000 step:5.5 label:@"$" singularLabel:@"$"],
                                                [SCISetting linkCellWithTitle:@"Bağlantı hücresi" subtitle:@"Simge ile" icon:[SCISymbol symbolWithName:@"link" color:[UIColor systemTealColor] size:20.0] url:@"https://google.com"],
                                                [SCISetting linkCellWithTitle:@"Bağlantı hücresi" subtitle:@"Görsel ile" imageUrl:@"https://i.imgur.com/c9CbytZ.png" url:@"https://google.com"],
                                                [SCISetting buttonCellWithTitle:@"Düğme hücresi"
                                                                           subtitle:@""
                                                                               icon:[SCISymbol symbolWithName:@"oval.inset.filled"]
                                                                             action:^(void) { [SCIUtils showConfirmation:^(void){}]; }
                                                ],
                                                [SCISetting menuCellWithTitle:@"Menü hücresi" subtitle:@"Sağdaki değeri değiştirin" menu:[self menus][@"test"]],
                                                [SCISetting navigationCellWithTitle:@"Gezinme hücresi"
                                                                           subtitle:@""
                                                                               icon:[SCISymbol symbolWithName:@"rectangle.stack"]
                                                                        navSections:@[@{
                                                                            @"header": @"",
                                                                            @"rows": @[]
                                                                        }]
                                                ]
                                            ],
                                            @"footer": @"_ Example"
                                        }
                                        ]
                ]
            ]
        },
        @{
            @"header": @"Emeği geçenler",
            @"rows": @[
                [SCISetting linkCellWithTitle:@"Geliştirici" subtitle:@"SoCuul" imageUrl:@"https://i.imgur.com/c9CbytZ.png" url:@"https://socuul.dev"],
                [SCISetting linkCellWithTitle:@"Türkçe & v460 Uyarlama" subtitle:@"YOmeRU" imageUrl:@"https://avatars.githubusercontent.com/u/249258593" url:@"https://github.com/YOmeRU-pascal"],
                [SCISetting linkCellWithTitle:@"Kaynak kodu" subtitle:@"Projenin kaynak kodunu GitHub'da görüntüleyin" imageUrl:@"https://i.imgur.com/BBUNzeP.png" url:@"https://github.com/YOmeRU-pascal/YOmeRU_INSTA"]
            ],
            @"footer": [NSString stringWithFormat:@"YOmeRU_INSTA %@\n\nInstagram v%@", SCIVersionString, [SCIUtils IGVersionString]]
        }
    ];
}


// MARK: - Title

///
/// This is the title displayed on the initial settings page view controller
///

+ (NSString *)title {
    return @"YOmeRU INSTA";
}


// MARK: - Menus

///
/// This returns a dictionary where each key corresponds to a certain menu that can be displayed.
/// Each "propertyList"  item is an NSDictionary containing the following items:
///
/// `"defaultsKey"`: The key to save the selected value under in NSUserDefaults
///
/// `"value"`: A unique string corresponding to the menu item which is selected
///
/// `"requiresRestart"`: (optional) Causes a popup to appear detailing you have to restart to use these features
///

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wundeclared-selector"

+ (NSDictionary *)menus {
    return @{
        @"reels_tap_control": [UIMenu menuWithChildren:@[
            [UICommand commandWithTitle:@"Varsayılan"
                                    image:nil
                                    action:@selector(menuChanged:)
                            propertyList:@{
                                @"defaultsKey": @"reels_tap_control",
                                @"value": @"default",
                                @"requiresRestart": @YES
                            }
            ],
            [UIMenu menuWithTitle:@""
                            image:nil
                        identifier:nil
                            options:UIMenuOptionsDisplayInline
                            children:@[
                                [UICommand commandWithTitle:@"Duraklat/Oynat"
                                                        image:nil
                                                        action:@selector(menuChanged:)
                                                propertyList:@{
                                                    @"defaultsKey": @"reels_tap_control",
                                                    @"value": @"pause",
                                                    @"requiresRestart": @YES
                                                }
                                ],
                                [UICommand commandWithTitle:@"Sesi kapat/aç"
                                                        image:nil
                                                        action:@selector(menuChanged:)
                                                propertyList:@{
                                                    @"defaultsKey": @"reels_tap_control",
                                                    @"value": @"mute",
                                                    @"requiresRestart": @YES
                                                }
                                ]
                            ]
            ]
        ]],

        @"nav_icon_ordering": [UIMenu menuWithChildren:@[
            [UICommand commandWithTitle:@"Varsayılan"
                                    image:nil
                                    action:@selector(menuChanged:)
                            propertyList:@{
                                @"defaultsKey": @"nav_icon_ordering",
                                @"value": @"default",
                                @"requiresRestart": @YES
                            }
            ],
            [UIMenu menuWithTitle:@""
                            image:nil
                        identifier:nil
                            options:UIMenuOptionsDisplayInline
                            children:@[
                                [UICommand commandWithTitle:@"Klasik"
                                                        image:nil
                                                        action:@selector(menuChanged:)
                                                propertyList:@{
                                                    @"defaultsKey": @"nav_icon_ordering",
                                                    @"value": @"classic",
                                                    @"requiresRestart": @YES
                                                }
                                ],
                                [UICommand commandWithTitle:@"Standart"
                                                        image:nil
                                                        action:@selector(menuChanged:)
                                                propertyList:@{
                                                    @"defaultsKey": @"nav_icon_ordering",
                                                    @"value": @"standard",
                                                    @"requiresRestart": @YES
                                                }
                                ],
                                [UICommand commandWithTitle:@"Alternatif"
                                                        image:nil
                                                        action:@selector(menuChanged:)
                                                propertyList:@{
                                                    @"defaultsKey": @"nav_icon_ordering",
                                                    @"value": @"alternate",
                                                    @"requiresRestart": @YES
                                                }
                                ]
                            ]
            ]
        ]],
        @"swipe_nav_tabs": [UIMenu menuWithChildren:@[
            [UICommand commandWithTitle:@"Varsayılan"
                                    image:nil
                                    action:@selector(menuChanged:)
                            propertyList:@{
                                @"defaultsKey": @"swipe_nav_tabs",
                                @"value": @"default",
                                @"requiresRestart": @YES
                            }
            ],
            [UIMenu menuWithTitle:@""
                            image:nil
                        identifier:nil
                            options:UIMenuOptionsDisplayInline
                            children:@[
                                [UICommand commandWithTitle:@"Açık"
                                                        image:nil
                                                        action:@selector(menuChanged:)
                                                propertyList:@{
                                                    @"defaultsKey": @"swipe_nav_tabs",
                                                    @"value": @"enabled",
                                                    @"requiresRestart": @YES
                                                }
                                ],
                                [UICommand commandWithTitle:@"Kapalı"
                                                        image:nil
                                                        action:@selector(menuChanged:)
                                                propertyList:@{
                                                    @"defaultsKey": @"swipe_nav_tabs",
                                                    @"value": @"disabled",
                                                    @"requiresRestart": @YES
                                                }
                                ]
                            ]
            ]
        ]],

        @"dw_video_quality": [UIMenu menuWithChildren:@[
            [UICommand commandWithTitle:@"Her seferinde sor"
                                    image:nil
                                    action:@selector(menuChanged:)
                            propertyList:@{
                                @"defaultsKey": @"dw_video_quality",
                                @"value": @"ask"
                            }
            ],
            [UICommand commandWithTitle:@"Otomatik: En Yüksek Kalite"
                                    image:nil
                                    action:@selector(menuChanged:)
                            propertyList:@{
                                @"defaultsKey": @"dw_video_quality",
                                @"value": @"highest"
                            }
            ],
            [UICommand commandWithTitle:@"Otomatik: Orta / Veri Tasarrufu"
                                    image:nil
                                    action:@selector(menuChanged:)
                            propertyList:@{
                                @"defaultsKey": @"dw_video_quality",
                                @"value": @"medium"
                            }
            ]
        ]],

        @"test": [UIMenu menuWithChildren:@[
            [UIMenu menuWithTitle:@""
                            image:nil
                        identifier:nil
                            options:UIMenuOptionsDisplayInline
                            children:@[
                                [UICommand commandWithTitle:@"ABC"
                                                        image:nil
                                                        action:@selector(menuChanged:)
                                                propertyList:@{
                                                    @"defaultsKey": @"test_menu_cell",
                                                    @"value": @"abc"
                                                }
                                ],
                                [UICommand commandWithTitle:@"123"
                                                        image:nil
                                                        action:@selector(menuChanged:)
                                                propertyList:@{
                                                    @"defaultsKey": @"test_menu_cell",
                                                    @"value": @"123"
                                                }
                                ]
                            ]
            ],
            [UICommand commandWithTitle:@"Yeniden başlatma gerektirir"
                                  image:nil
                                 action:@selector(menuChanged:)
                           propertyList:@{
                               @"defaultsKey": @"test_menu_cell",
                               @"value": @"requires_restart",
                               @"requiresRestart": @YES
                           }
            ],
        ]]
    };
}

#pragma clang diagnostic pop

@end

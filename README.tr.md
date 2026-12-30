[English](README.md) · **Türkçe**

# Baton — kodlama ajanları arasında bayrağı devret

> `HANDOFF.md` dosyaları yazan ve onlardan devam eden, küçük ve bağımlılıksız bir **Agent Skill**. Yeni bir oturum, model ya da araç işe sıfırdan başlamadan devam edebilir.

![Demo: 1. oturum HANDOFF.md yazıyor, başka bir modeldeki yeni oturum kaldığı yerden devam edip sürümü tamamlıyor](assets/demo.gif)

*Gerçek bir test çalıştırmasının 31 saniyeye kısaltılmış kaydı (OpenCode 2.2.7, `deepseek-v4.1-flash-free` → `big-pickle`). Bütün kayıtlar: [docs/test-log.md](docs/test-log.md).*

**Durum:** `v0.1.0` ([sürüm](https://github.com/v1rango/baton-skill/releases/tag/v0.1.0)) — OpenCode 2.2.7'de uçtan uca test edildi: iki model arasında oluşturma ve devam etme, `.opencode/skills` ve `.claude/skills` yolları ve sınır durumları (eksik, eskimiş ya da birden çok devir dosyası, gizli bilgilerin maskelenmesi, tetikleyici ifadeler). Gerçek bir Claude Code ya da Codex denemesi henüz yapılmadı: [issue'lara](https://github.com/v1rango/baton-skill/issues) ve [docs/test-log.md](docs/test-log.md) dosyasına bak.

## Sorun

İşin ortasındasın. Bağlam neredeyse doldu, OpenCode'dan Claude Code'a ya da Codex'e geçmek istiyorsun veya bugünlük bırakıyorsun. Sonraki oturum hiçbir şey bilmez: ne hedefi, ne kararları, ne de daha önce işe yaramayan yolları. Ajan da ya depoyu baştan okur, ya aynı çıkmaz sokaklara girer ya da her şeyi sana yeniden sorar.

## Baton ne yapar

- **Oluşturur** — "write a handoff" de; ajan kısa bir `HANDOFF.md` yazar. İçinde hedef, durum, değişen dosyalar, kararlar, doğrulanmış sonuçlar, çıkmaz sokaklar, açık sorular, sonraki adımlar, kısıtlar ve kopyalayıp yapıştırabileceğin bir devam istemi bulunur.
- **Devam eder** — yeni bir oturumda "resume from HANDOFF.md" de. Ajan dosyayı okur, deponun durumunu onunla karşılaştırıp doğrular ve 1. adımdan devam eder.
- **Günceller** — bir aşama tamamlanınca devir dosyası yerinde güncellenir.

Model çağrısı yok, bağımlılık yok, sunucu yok. Yalnızca bir skill dosyası, bir şablon, bir doğrulama betiği ve bir demo.

## Kurulum

Baton standart bir Agent Skills klasörüdür (kökünde `SKILL.md` bulunur). `baton` adlı bir skill klasörü olarak kopyala ya da klonla.

**OpenCode** (kendiliğinden bulunan yollar):

```bash
# global (all projects)
git clone https://github.com/v1rango/baton-skill ~/.config/opencode/skills/baton

# or project-level
mkdir -p .opencode/skills
cp -r /path/to/baton-skill .opencode/skills/baton
```

OpenCode, uyumlu skill'leri `~/.claude/skills`, `~/.agents/skills`, `.claude/skills` ve `.agents/skills` klasörlerinde de bulur.

**Agent Skills ile uyumlu diğer araçlar:** klasörü `.claude/skills/baton/` yoluna (Claude Code) ya da kullandığın aracın skill klasörüne koy. Baton'ın asıl amacı bu araçlar arası uyumdur; gerçekte nelerin test edildiği [ROADMAP.md](ROADMAP.md) dosyasında.

## Kullanım

Bir kodlama ajanı oturumunda:

```text
Write a handoff. I'm switching to another tool.
```

Sonra yeni oturumda (aynı depoda):

```text
Read HANDOFF.md, verify the repo state, and continue from Next step 1.
```

Ya da kısaca:

```text
Resume from handoff.
```

## İçinde ne var

| Yol | Ne işe yarar |
|---|---|
| `SKILL.md` | Skill tanımı ve oluşturma / devam etme / güncelleme yönergeleri |
| `references/TEMPLATE.md` | `HANDOFF.md` dosyasının birebir iskeleti (10 zorunlu bölüm) |
| `references/EXAMPLES.md` | İyi ve kötü örnekler |
| `scripts/validate.sh` | Zorunlu bölümleri, satır sayısını ve göze çarpan gizli bilgileri denetler |
| `demo/HANDOFF.md` | Doldurulmuş, gerçekçi bir örnek |
| `assets/demo.gif` | Gerçek bir oluşturma → devam etme çalıştırmasının 31 saniyelik demosu |
| `docs/test-log.md` | Canlı test çalıştırmaları, bulunan hatalar ve düzeltmeler |
| `CHANGELOG.md` | Sürüm geçmişi |

Herhangi bir devir dosyasını doğrulamak için:

```bash
sh scripts/validate.sh demo/HANDOFF.md
```

## Neyle test edildi

Gerçek oluşturma ve yeni oturumda devam etme çalıştırmaları. Bütün kayıtlar, hatalar ve düzeltmeler: [docs/test-log.md](docs/test-log.md).

| Araç | Sürüm | Model | Skill yolu | Doğrulanan |
|---|---|---|---|---|
| OpenCode | 2.2.7 | `opencode/deepseek-v4.1-flash-free` | `.opencode/skills/baton` | oluşturma, eksik / eskimiş / birden çok devir dosyası, tetikleyici ifadeler, gizli bilgilerin maskelenmesi |
| OpenCode | 2.2.7 | `opencode/big-pickle` | `.opencode/skills/baton` | başka bir modelin yazdığı devirden devam etti; doğruladı, sürümü yükseltti, commit'ledi, etiketledi |
| OpenCode (Claude Code ile uyumlu yol) | 2.2.7 | `opencode/deepseek-v4.1-flash-free` | `.claude/skills/baton` | skill `.claude/skills` yolundan yüklendi, gizli bilgilerin maskelenmesi |
| Claude Code | — | — | `.claude/skills/baton` | henüz test edilmedi — [#1](https://github.com/v1rango/baton-skill/issues/1) |
| Codex CLI | — | — | — | henüz test edilmedi — [#2](https://github.com/v1rango/baton-skill/issues/2) |

Ortam: Linux, Node 26.13.1, git 2.56.1, POSIX `sh`. Skill'in kendisinin çalışırken hiçbir bağımlılığı yoktur.

## Tasarım ilkeleri

- **Kısa** — en fazla 120 satır; düz yazı yerine yollar, komutlar ve hataların tam metni.
- **Denetlenebilir** — `Verified`, komutun çalıştırıldığı ve sonucunun görüldüğü anlamına gelir; geri kalan her şey doğrulanmamış olarak işaretlenir.
- **Çıkmaz sokakları hatırlar** — sonraki ajan, işe yaramamış yolları yineleyerek vakit kaybetmez.
- **Güvenli** — gizli bilgi yazılmaz; doğrulama betiği yaygın anahtar kalıplarını işaretler.
- **Taşınabilir** — [Agent Skills belirtimine](https://agentskills.io/specification) uyan düz Markdown ve POSIX `sh`.

## Yol haritası

[ROADMAP.md](ROADMAP.md) dosyasına bak. Kısaca: gerçek bir OpenCode oturumunda test et → hatalardan öğrenip iyileştir → araçlar arası denetimler → demolu `v0.1.0` sürümü → kapanmış oturumlardan devir dosyası çıkarmak için isteğe bağlı `v0.2` CLI/MCP.

## Lisans

[MIT](LICENSE)

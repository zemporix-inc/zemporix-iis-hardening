# Zemporix IIS Hardening

Microsoft IIS sunucularında güvenlik ayarlarını site ve sunucu kapsamlarında
denetleyen, güvenli kontrolleri onaylı biçimde uygulayan PowerShell modülüdür.
Proje **zemporix-inc** tarafından geliştirilir ve MIT lisansı ile yayımlanır.

## Neleri denetler?

- Dizin listeleme ve ayrıntılı hata gösterimi
- `Server` bilgi başlığının kaldırılması
- Request Filtering ve çift kaçış ayarı
- WebDAV durumu
- Güvenlik yanıt başlıkları
- HTTPS binding varlığı

Baseline dengeli bir başlangıç noktasıdır; uygulama kimlik doğrulaması veya
iş mantığı güvenliğini ölçmez. HTTPS sertifikası oluşturmak bilinçli olarak
otomasyon dışında tutulmuştur.

## Gereksinimler

- IIS 10 ve WebAdministration PowerShell modülü
- Windows PowerShell 5.1 veya PowerShell 7 uyumlu Windows oturumu
- Denetim için IIS yapılandırmasını okuma yetkisi
- Düzeltme ve yedek için yükseltilmiş oturum
- Testler için Pester 5

## Kurulum

```powershell
git clone https://github.com/zemporix-inc/zemporix-iis-hardening.git
cd zemporix-iis-hardening
Import-Module ./Zemporix.IISHardening.psd1 -Force
```

## Denetim

```powershell
$bulgular = Test-ZxIISHardening -Site 'Default Web Site'
$bulgular | Format-Table Id,Severity,Status,Expected,Actual
```

Önce yapılandırma yedeği alın:

```powershell
Backup-ZxIISConfiguration -Name 'change-2026-001-before'
```

Planlanan değişiklikleri görün ve ardından seçili kontrolleri uygulayın:

```powershell
Invoke-ZxIISHardening -Site 'Default Web Site' -WhatIf
Invoke-ZxIISHardening -Site 'Default Web Site' `
  -IncludeControl ZX-IIS-001,ZX-IIS-004 -Confirm
```

Yapılandırılmış yönetici hesabıyla ayrı bir IIS hardening süreci başlatmak için
yardımcı script'i kullanın. Parola kaynak kodunda tutulmaz; çalışma anında
güvenli istemle alınır:

```powershell
./scripts/Invoke-ZxIISHardeningAsAdmin.ps1 `
  -Site 'Default Web Site' -WhatIfMode
./scripts/Invoke-ZxIISHardeningAsAdmin.ps1 `
  -Site 'Default Web Site' `
  -IncludeControl ZX-IIS-001,ZX-IIS-004
```

Hesabın hedef IIS sunucusunda yerel yönetici olması ve IIS yapılandırmasını
değiştirme yetkisine sahip olması gerekir. Üretim otomasyonunda parolayı
script'e yazmak yerine SecretManagement, Windows Credential Manager veya
kurumun gizli bilgi kasasını kullanın.

## Çalışma modeli

`Test-ZxIISHardening` salt okunurdur ve her kontrol için `Pass`, `Fail` veya
`Error` üretir. `Invoke-ZxIISHardening`, yalnızca `remediable` işaretli
kontrolleri uygular ve sonunda tekrar denetim yapar. Bu sayede değişiklik
sonrası gerçek durum aynı çıktı modelinde görülür.

## Operasyonel güvenlik

Başlık eklemek uygulamanın web.config ayarlarıyla çakışabilir. Request
Filtering kuralları eski URL biçimlerini reddedebilir. Değişikliği önce staging
ortamında deneyin, kritik URL'lere sentetik test uygulayın ve yedeğin geri
dönüşünü doğrulayın. Modül uygulama havuzunu açıkça recycle etmez; IIS bazı
yapılandırma değişikliklerinde bunu kendisi yapabilir.

HTTPS bulgusu otomatik giderilmez. Doğru sertifika, SNI ve bağlama bilgisi
kurumun sertifika yaşam döngüsüne bağlıdır.

## Baseline geliştirme ve test

Yeni kontroller `baselines/iis-balanced.json` içinde benzersiz `ZX-IIS-*`
kimliğiyle tanımlanır. Site/sunucu kapsamı ve düzeltilebilirlik açıkça
belirtilmelidir.

```powershell
Invoke-Pester ./tests
```

Ayrıntılı değişiklik sırası için
[docs/DEGISIKLIK-YONETIMI.md](docs/DEGISIKLIK-YONETIMI.md) belgesini okuyun.

## Lisans ve sahiplik

Telif hakkı 2026 **zemporix-inc**. Kod [MIT Lisansı](LICENSE) altındadır.
Güvenlik bildirimi için [SECURITY.md](SECURITY.md) kullanılmalıdır.

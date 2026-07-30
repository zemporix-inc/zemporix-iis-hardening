# Değişiklik yönetimi

Her düzeltmeden önce `Backup-ZxIISConfiguration` ile applicationHost.config
yedeği alın ve `-WhatIf` çıktısını değişiklik kaydına ekleyin. Site bazlı
başlıklar uygulamanın kendi başlıklarıyla çakışabilir; staging ortamında yanıt
başlıklarını doğrulayın.

HTTPS binding otomatik oluşturulmaz çünkü sertifika seçimi, SNI, port ve
merkezi sertifika deposu bilgisi gerektirir. Bu bulgu sertifika yaşam döngüsü
sistemi üzerinden giderilmelidir.

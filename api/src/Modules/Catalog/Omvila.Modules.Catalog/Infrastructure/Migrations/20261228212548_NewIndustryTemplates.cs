using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Omvila.Modules.Catalog.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class NewIndustryTemplates : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Platform verisi, var olan şablonlar değişmez. İçerik: docs/urun/hazir-hizmet-listeleri.md (T-191, Dilim 14).
            migrationBuilder.Sql("""
                INSERT INTO catalog.service_templates (id, industry_code, category_name, name, default_duration_minutes, sort_order, is_active) VALUES
                ('b5d43a45-87dd-5f75-879a-4a110e57d91b', 'tattoo', 'Dövme', 'Küçük dövme', 60, 1, true),
                ('17a86470-8915-525e-80b0-016f62fb9b9e', 'tattoo', 'Dövme', 'Orta boy dövme', 180, 2, true),
                ('2bd52849-978b-51d8-9a10-002b24b5cc19', 'tattoo', 'Dövme', 'Tam gün seans', 420, 3, true),
                ('e65d783c-451b-5e3d-8a54-fd07dc3a8f0a', 'tattoo', 'Dövme', 'Rötuş', 60, 4, true),
                ('d6aa8e08-22b2-5118-9a2b-f134fc5b030f', 'tattoo', 'Dövme', 'Kapatma dövmesi', 240, 5, true),
                ('398b4055-1b0e-5c51-b877-1915d5e10665', 'tattoo', 'Görüşme', 'Tasarım görüşmesi', 30, 6, true),
                ('6e95cba9-548f-501a-829f-d537941cf1a1', 'tattoo', 'Piercing', 'Kulak piercing', 30, 7, true),
                ('86594b45-d48d-5258-bb27-b1891d2e493b', 'tattoo', 'Piercing', 'Burun piercing', 30, 8, true),
                ('7581cdf3-2f8c-5d59-97cc-d4de33f46c66', 'tattoo', 'Piercing', 'Takı değişimi', 15, 9, true),
                ('116917e4-dbf4-5427-ad45-b13ea06105f8', 'pet_grooming', 'Köpek', 'Küçük ırk tıraş ve banyo', 90, 1, true),
                ('93e2f0fd-63cd-5325-862d-6aef6089d82c', 'pet_grooming', 'Köpek', 'Orta ırk tıraş ve banyo', 120, 2, true),
                ('cc4ad827-a89e-5c08-a402-d7d524e654f5', 'pet_grooming', 'Köpek', 'Büyük ırk tıraş ve banyo', 180, 3, true),
                ('06631bd4-20fc-57f6-ad05-5916e3310fc9', 'pet_grooming', 'Köpek', 'Banyo ve fön', 60, 4, true),
                ('ae2ca7ee-7538-5c26-b860-2db0a9e5cbf8', 'pet_grooming', 'Kedi', 'Kedi tıraşı', 60, 5, true),
                ('701d7c5e-9f26-5811-b4eb-3ab76ef8c614', 'pet_grooming', 'Kedi', 'Kedi banyosu', 60, 6, true),
                ('d894458b-db6b-57b3-bdee-d8edf390b18f', 'pet_grooming', 'Bakım', 'Tüy açma ve tarama', 45, 7, true),
                ('207e0c82-d527-5398-bf89-e9a8289a5c42', 'pet_grooming', 'Bakım', 'Tırnak kesimi', 15, 8, true),
                ('9a16c9fd-968a-5253-a8e7-c33069b6f6b6', 'personal_training', 'Birebir', 'Tanışma ve hedef görüşmesi', 30, 1, true),
                ('20f80439-3468-5372-b6a0-0f4d3679715f', 'personal_training', 'Birebir', 'Kişisel antrenman', 60, 2, true),
                ('fe2fc272-84f2-5e86-b591-77657b166af7', 'personal_training', 'Birebir', 'Birebir reformer pilates', 50, 3, true),
                ('10572f8e-f41b-5f56-a547-ad2db16e5d80', 'personal_training', 'Birebir', 'Birebir mat pilates', 50, 4, true),
                ('06737edd-9b83-586f-b93a-87efecba0bb0', 'personal_training', 'Birebir', 'Birebir yoga', 60, 5, true),
                ('6c217fdb-4ce2-59e6-b147-0175550add70', 'personal_training', 'Birebir', 'Online antrenman', 45, 6, true),
                ('1a1fa0e9-ed3f-5547-ae59-c7c7e339eed9', 'personal_training', 'Program', 'Antrenman programı görüşmesi', 45, 7, true),
                ('4e60ef7d-1421-5a7d-bb67-935a1844e6f2', 'tutoring', 'Okul dersleri', 'Matematik dersi', 60, 1, true),
                ('2ed77b33-1426-55b2-a46d-da19b3c5972e', 'tutoring', 'Okul dersleri', 'Fen dersi', 60, 2, true),
                ('b8596c53-021d-5b99-98da-2944460e49f5', 'tutoring', 'Okul dersleri', 'Sınav hazırlık dersi', 90, 3, true),
                ('ee5ef2a6-dfbe-599a-8666-dbf8fe5252ea', 'tutoring', 'Dil', 'İngilizce dersi', 60, 4, true),
                ('a9f90dc8-43e5-58eb-846c-08ebbbd27135', 'tutoring', 'Dil', 'Konuşma pratiği', 45, 5, true),
                ('3061e3f5-00d3-551c-8e6b-6894284e94bf', 'tutoring', 'Müzik', 'Piyano dersi', 45, 6, true),
                ('20649bba-7fe3-523b-b989-fc20c6899357', 'tutoring', 'Müzik', 'Gitar dersi', 45, 7, true),
                ('46d22bd3-8cd6-53a9-a0ba-f85610993f71', 'tutoring', 'Müzik', 'Şan dersi', 45, 8, true),
                ('4f87d6c1-235e-510f-96a2-c49ffdca5c1e', 'tutoring', 'Görüşme', 'Seviye belirleme', 30, 9, true),
                ('f099bfe8-52e6-5389-9db4-9f4ed7730c23', 'photography', 'Stüdyo çekimi', 'Portre çekimi', 60, 1, true),
                ('80defab4-68b5-5a9b-9287-f9626bb17f94', 'photography', 'Stüdyo çekimi', 'Vesikalık ve biyometrik', 15, 2, true),
                ('32003e59-8f70-5f84-a6a2-fa58283e038c', 'photography', 'Stüdyo çekimi', 'Aile çekimi', 90, 3, true),
                ('26fa16af-07f2-5282-8d1e-f408e23aad75', 'photography', 'Stüdyo çekimi', 'Yenidoğan çekimi', 180, 4, true),
                ('74966a2d-80d2-5848-af98-86bf5885a339', 'photography', 'Stüdyo çekimi', 'Hamile çekimi', 90, 5, true),
                ('69cef598-2200-5769-af4d-00908ef4c7eb', 'photography', 'Stüdyo çekimi', 'Çift çekimi', 60, 6, true),
                ('d545eba4-b6b0-5e78-85cf-9212de61b6c4', 'photography', 'Stüdyo çekimi', 'Ürün çekimi', 120, 7, true),
                ('57dfb9a9-6bf3-5692-8fa1-9566171b4556', 'photography', 'Görüşme', 'Çekim öncesi görüşme', 30, 8, true),
                ('4c8ed5b5-6f1e-590e-95c2-c25b33aeb6cd', 'photography', 'Görüşme', 'Fotoğraf seçimi', 45, 9, true),
                ('8ce400a4-8e95-58ee-ba7a-e0f35fa52c7f', 'consulting', 'Görüşme', 'Tanışma görüşmesi', 30, 1, true),
                ('dcc5c7c9-6b76-5bf6-a3fe-3f3c3d835c7f', 'consulting', 'Görüşme', 'Danışmanlık görüşmesi', 60, 2, true),
                ('86275f25-462e-5a52-b076-b7faf171c714', 'consulting', 'Görüşme', 'Online görüşme', 45, 3, true),
                ('ded7c291-b7a4-54b6-8ea8-2831e8fd48e7', 'consulting', 'Koçluk', 'Kariyer koçluğu', 60, 4, true),
                ('57367a5a-a720-5761-addd-e2b5164f2f48', 'consulting', 'Koçluk', 'Yaşam koçluğu', 60, 5, true),
                ('f7fedcb8-275c-5976-b0fa-7c5ca58d1884', 'consulting', 'Koçluk', 'Öğrenci koçluğu', 45, 6, true);
                """);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // Şablondan eklenmiş hizmetlerin şablonla bağı yoktur; yalnız platform listesi geri alınır.
            migrationBuilder.Sql("""
                DELETE FROM catalog.service_templates
                WHERE industry_code IN ('tattoo', 'pet_grooming', 'personal_training', 'tutoring', 'photography', 'consulting');
                """);
        }
    }
}

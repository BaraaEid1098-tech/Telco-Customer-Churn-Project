من فولدر المشروع اللي فيه docker-compose.yml شغّل:
docker compose up --build -d
نفس الكومند ينفع لو مسحت الكونتينرات والـ images والـ volumes. Docker هينزّل الـ images المطلوبة، يبني خدمات المشروع، ويعمل volume جديد. قاعدة البيانات هتترستر من DB/ChurnPredictionDB.bak، فهتبدأ بالبيانات الموجودة في النسخة الاحتياطية.

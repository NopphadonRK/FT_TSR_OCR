โปรเจกต์นี้มีจุดประสงค์เพื่อปรับปรุง (Fine-tune) โมเดล Tesseract OCR สำหรับภาษาไทย เพื่อให้มีความแม่นยำในการอ่านข้อความจากภาพได้ดีขึ้น โดยใช้ชุดข้อมูลที่ปรับแต่งเอง

💻 การติดตั้ง
คุณต้องติดตั้ง Tesseract OCR และ training tools ที่จำเป็นผ่าน Homebrew:

Bash

brew install tesseract
brew install tesseract-lang-data

📂 โครงสร้างโปรเจกต์
FT_TSR_OCR/
├── dataset/
│   └── train/               # รูปภาพสำหรับการฝึก (.tif) # ข้อมูล Bounding Box (.box) # ข้อมูลข้อความจริง (.gt.txt)
│   │   ├── .tif           
│   │   ├── .box
│   │   └── .gt.txt        
│   └── lstmf_files/         # ไฟล์ .lstmf ที่สร้างขึ้น
├── model_output/            # โฟลเดอร์สำหรับผลลัพธ์
├── output/                  # สำหรับเก็บ .checkpoint
├── trained_model/           # โมเดลภาษาไทยเริ่มต้น (.lstm) !!หาโหลดได้ตาม repo github ของ teseract
├── create_lstmf_files.sh    # สคริปต์สำหรับสร้างไฟล์ .lstmf !!อย่าลืมแก้ไข path ใน file create_lstmf_files.sh
├── train_listfile.txt       # รายชื่อไฟล์ .lstmf !!ได้จากการ run command "combine_tessdata"
└── README.md

🚀 ขั้นตอนการ Fine-tune
1. การเตรียมข้อมูล
ตรวจสอบให้แน่ใจว่าไฟล์ .tif, .box, และ .gt.txt ที่มีชื่อเดียวกันอยู่ในโฟลเดอร์ dataset/images/

รันสคริปต์ create_lstmf_files.sh เพื่อแปลงไฟล์ภาพทั้งหมดให้เป็นไฟล์ .lstmf สำหรับการฝึก:

Bash

./create_lstmf_files.sh
สร้างไฟล์ train_listfile.txt ที่บรรจุรายชื่อของไฟล์ .lstmf ทั้งหมด:

Bash

ls -1 output/*.lstmf > train_listfile.txt

2. การฝึกโมเดล (Training)
*** ถ้ายังไม่มี .lstm ให้ รัน :
combine_tessdata -e <ชื่อภาษา>.traineddata <ชื่อโฟลเดอร์สำหรับผลลัพธ์>/ 
ex. combine_tessdata -e trained_model/tha_ft.traineddata trained_model/tha_ft.lstm
*

ตั้งค่า TESSDATA_PREFIX ให้ชี้ไปยังโฟลเดอร์ที่มีไฟล์ .traineddata ของคุณ (เช่น trained_model หรือ /usr/local/share/tessdata/):

Bash

export TESSDATA_PREFIX=./trained_model
เริ่มการฝึกโมเดลด้วยคำสั่ง lstmtraining โดยใช้โมเดล tha.lstm เป็นพื้นฐาน และตั้งค่า --max_iterations ตามความเหมาะสม:

Bash

lstmtraining \
  --continue_from trained_model/tha.lstm \
  --traineddata ./trained_model/tha.traineddata \
  --model_output tha_finetune \
  --train_listfile train_listfile.txt \
  --max_iterations 3000 \
  --debug_interval -1

3. การสร้างไฟล์โมเดลที่ใช้งานได้
เมื่อการฝึกเสร็จสิ้นและได้ไฟล์ checkpoint ที่ดีที่สุดแล้ว คุณต้องแปลงไฟล์นั้นให้เป็น .traineddata เพื่อนำไปใช้งาน:

ใช้คำสั่ง lstmtraining อีกครั้งพร้อมกับ --stop_training โดยชี้ไปยังไฟล์ checkpoint ที่มีค่า BCER (Bisection of Character Error Rate) ต่ำที่สุด:

Bash

lstmtraining \
  --stop_training \
  --continue_from tha_finetune_3.149_852_3000.checkpoint \
  --traineddata ./trained_model/tha.traineddata \
  --model_output tha_finetune.traineddata

✅ การนำไปใช้งาน
คัดลอกไฟล์ tha_finetune.traineddata ที่ได้ไปยังโฟลเดอร์ tessdata ของ Tesseract (โดยทั่วไปคือ /usr/local/share/tessdata/) จากนั้นคุณสามารถเรียกใช้โมเดลใหม่ของคุณได้:

Bash

tesseract path/to/your/image.png output_text -l tha_finetune
หมายเหตุ: โปรดตรวจสอบพาธของไฟล์และโฟลเดอร์ให้ถูกต้องตามโครงสร้างโปรเจกต์ของคุณ
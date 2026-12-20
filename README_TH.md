# TriScreen Deck Presenter Pro (v1.1.3) — ชุดแก้ไขสมบูรณ์สำหรับ Build `.exe`

ไฟล์ทั้งหมดใน ZIP นี้อยู่ที่ **ระดับบนสุด (Flat Root)** ไม่มีโฟลเดอร์ครอบซ้อน แตกไฟล์แล้วใช้งานหรืออัปโหลดขึ้น GitHub ได้ทันที

## สิ่งที่แก้ไขจาก v1.1.1 → v1.1.3
1. **แก้ไฟล์ `triscreen_presenter.py` สำหรับโหมด `.exe` และงานสด:**
   - ตรวจ `hasattr(sys.stdout, "write")` ใน `setup_logging()` และป้องกัน `sys.__excepthook__` เมื่อ `sys.stderr` เป็น `None` ในโหมด `--windowed`
   - ใส่ `CREATE_NO_WINDOW` ให้คำสั่งเรียก LibreOffice บน Windows เพื่อไม่ให้หน้าต่าง CMD กระพริบขึ้นจอ
   - เพิ่ม `worker.deleteLater()` และขยายเวลารอปิด `QThread` เป็น 5 วินาทีใน `closeEvent()`
   - รีเซ็ต `_strip_pdf_path = ""` ใน `_clear_strip()` เพื่อป้องกันสถานะแถบสไลด์ค้างหลังลบ/ล้างคิว
   - เพิ่มการตรวจ `None` ใน `_sync_queue_from_widget()` และ `_render_next_thumb_batch()` และจับ `RuntimeError` ใน `_reinforce_geometry()` กันกรณีถอดสายจอระหว่างเปลี่ยนความละเอียด
2. **แก้โครงสร้าง ZIP และ GitHub Actions Workflow (`build-windows.yml`):**
   - เอาโฟลเดอร์ `TriScreen_Presenter_Pro/` ที่ครอบซ้อนออก + ใส่สำเนา `build-windows.yml` แบบไม่ถูกซ่อนไว้หน้าแรก
   - ใช้ `on: push:` รองรับทุกชื่อ default branch คู่กับ `workflow_dispatch:`
   - เอา `cache: "pip"` ออก, ใช้ PowerShell array (`$pyArgs = @(...)`) แทน backtick และตรวจหาไฟล์ทั้ง root และโฟลเดอร์ย่อยอัตโนมัติ
   - อ้างอิง Action เวอร์ชันปัจจุบัน (`actions/checkout@v7`, `actions/setup-python@v7`, `actions/upload-artifact@v7`)
3. **แก้ชุด Build ในเครื่อง Windows (`build_exe.bat`, `build_exe.ps1`, `run_app.bat`, `requirements.txt`, `TriScreen_Presenter.spec`):**
   - คัดเลือก Python 64-bit เวอร์ชัน `3.10–3.13` (ให้ความสำคัญกับ `3.12` ก่อน) และสร้าง `.venv` ใหม่อัตโนมัติหากของเดิมเสียหายหรือเป็น 32-bit
   - ปักหมุด `PyMuPDF>=1.24.3,<2.0` เพื่อไม่ให้พ่วง ML layout / `onnxruntime` ที่ทำให้ไฟล์ `.exe` ใหญ่ขึ้นเกินจำเป็น
   - เพิ่ม `lxml>=5.0.0` และ hidden imports (`lxml.etree`, `lxml._elementpath`, `win32com`, `win32api`, `win32con`)

## วิธีสร้างไฟล์ `.exe`
### วิธีที่ 1: Build ผ่าน GitHub Actions (ไม่ต้องลง Python ในเครื่อง)
1. แตกไฟล์ ZIP แล้วอัปโหลดไฟล์ทั้งหมดขึ้นหน้าแรก (**root**) ของ Repository บน GitHub
2. กด **Add file → Create new file** → ตั้งชื่อ **`.github/workflows/build-windows.yml`** → คัดลอกเนื้อหาจากไฟล์ `build-windows.yml` ไปวาง → กด **Commit changes** ลง default branch
3. ไปที่แท็บ **Actions** → เลือก **`Build Windows EXE (TriScreen Presenter)`** → กด **Run workflow**
4. เมื่อขึ้นสีเขียว โหลด Artifact ได้ทั้ง `TriScreen_Presenter_OneFile` (`TriScreen_Presenter.exe`) และ `TriScreen_Presenter_OneDir` (เปิดเร็วกว่า เหมาะกับงานอีเวนต์สด)

### วิธีที่ 2: Build บนเครื่อง Windows เอง
1. ติดตั้ง **Python 3.12 (64-bit)** จาก python.org และติ๊ก **Add Python to PATH**
2. แตกไฟล์ ZIP แล้วดับเบิลคลิก **`build_exe.bat`** (หรือคลิกขวา **`build_exe.ps1` → Run with PowerShell**)
3. หากสำเร็จโฟลเดอร์ `dist\` จะเปิดขึ้นมาอัตโนมัติ หากติดปัญหาให้ดูท้ายไฟล์ `build_log.txt`

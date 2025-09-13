#include "pdfpage.h"
#include <godot_cpp/core/class_db.hpp>

using namespace godot;

void PDFPage::_bind_methods() {
}

godot::PDFPage::PDFPage()
{
}

PDFPage::PDFPage(PoDoFo::PdfPage *page)
{
    // Initialize any variables here.
}

PDFPage::~PDFPage() {
	// Add your cleanup here.
}

void PDFPage::_process(double delta) {
}
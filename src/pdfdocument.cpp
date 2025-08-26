#include "pdfdocument.h"
#include <godot_cpp/core/class_db.hpp>
#include <iostream>
using namespace godot;
using namespace PoDoFo;

void PDFDocument::_bind_methods() {
}

PDFDocument::PDFDocument() {
	// Initialize any variables here.
}

PDFDocument::~PDFDocument() {
	// Add your cleanup here.
}

void PDFDocument::load(String path_gd)
{
    const std::string_view &filepath = path_gd.utf8().get_data();
    mem_document= new PdfMemDocument();
    mem_document->Load(filepath);
 
	try {	
		int pages = mem_document->GetPages().GetCount();

        for (const PdfPage* page : mem_document->GetPages()) {
            
        }

		//Give all details of pdf
		godot::print_line("PDF loaded. Pages: " + String::num(pages));
	
		
	} catch (PdfError &e) {
		godot::print_line("PoDoFo error: " + String(e.what()));
	}
}

void PDFDocument::save(String path)
{
}

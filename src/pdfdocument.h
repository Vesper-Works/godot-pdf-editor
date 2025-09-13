#ifndef PDFDOCUMENT_H
#define PDFDOCUMENT_H

#include <podofo/podofo.h>
#include <godot_cpp/classes/control.hpp>

namespace godot {

class PDFDocument : public Control {
	GDCLASS(PDFDocument, Control)

private:
    PoDoFo::PdfMemDocument* mem_document;
protected:
	static void _bind_methods();

public:
	PDFDocument();
	~PDFDocument();

	void load(String path);
    void save(String path);

};

}



#endif
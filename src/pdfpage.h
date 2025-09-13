#ifndef GDEXAMPLE_H
#define GDEXAMPLE_H

#include <podofo/podofo.h>
#include <godot_cpp/classes/control.hpp>

namespace godot {

class PDFPage : public Control {
	GDCLASS(PDFPage, Control)

private:

protected:
	static void _bind_methods();

public:
	PDFPage();
	PDFPage(PoDoFo::PdfPage* page);
	~PDFPage();

	void _process(double delta) override;
};

}

#endif
#include "register_types.h"

#include "pdfpage.h"

#include <gdextension_interface.h>
#include <godot_cpp/core/defs.hpp>
#include <godot_cpp/godot.hpp>

#include <podofo/podofo.h>
#include <iostream>

using namespace godot;
using namespace PoDoFo;
using namespace std;

class PDFLoader : public Control
{
	GDCLASS(PDFLoader, Control);

protected:
	static void _bind_methods()
	{
		ClassDB::bind_method(D_METHOD("HelloWorld", "file_name"), &PDFLoader::HelloWorld);
		ClassDB::bind_method(D_METHOD("load_pdf", "file_name"), &PDFLoader::load_pdf);
	}

public:
	// String load_pdf(String path) {
	//     try {
	//         PoDoFo::PdfMemDocument doc(path.utf8().get_data());
	//         int pages = doc.GetPageCount();
	//         return String("PDF loaded. Pages: ") + String::num(pages);
	//     } catch (PoDoFo::PdfError &e) {
	//         return String("PoDoFo error: ") + String(e.what());
	//     }
	// } 

	void gorp(String file_name){
	
		const string_view &filename = file_name.utf8().get_data();
		PdfMemDocument document;
	}

	void load_pdf(String file_name)
	{
		const string_view &filename = file_name.utf8().get_data();
		try {
			PdfMemDocument document;
			document.Load(filename);
			
			int pages = document.GetPages().GetCount();
			//Give all details of pdf
			godot::print_line("PDF loaded. Pages: " + String::num(pages));
		
			

		} catch (PdfError &e) {
			godot::print_line("PoDoFo error: " + String(e.what()));
		}
	}

	void HelloWorld(String file_name)
	{
		const string_view &filename = file_name.utf8().get_data();

		// The document is written directly to filename while being created.
		PdfMemDocument document;

		// PdfPainter is the class which is able to draw text and graphics
		// directly on a PdfPage object.
		PdfPainter painter;

		// A PdfFont object is required to draw text on a PdfPage using a PdfPainter.
		// PoDoFo will find the font using fontconfig on your system and embed truetype
		// fonts automatically in the PDF file.
		PdfFont *font;

		try
		{
			// The PdfDocument object can be used to create new PdfPage objects.
			// The PdfPage object is owned by the PdfDocument will also be deleted automatically
			// by the PdfDocument object.
			//
			// You have to pass only one argument, i.e. the page size of the page to create.
			// There are predefined enums for some common page sizes.
			auto& page = document.GetPages().CreatePage(PdfPageSize::A4);

			// Set the page as drawing target for the PdfPainter.
			// Before the painter can draw, a page has to be set first.
			painter.SetCanvas(page);

			// Create a PdfFont object using the font "Arial".
			// The font is found on the system using fontconfig and embedded into the
			// PDF file. If Arial is not available, a default font will be used.
			//
			// The created PdfFont will be deleted by the PdfDocument.
			 font = document.GetFonts().SearchFont("Arial");

			// If the PdfFont object cannot be allocated return an error.
			if (font == nullptr)
				throw runtime_error("Invalid handle");

			auto &metrics = font->GetMetrics();
			cout << "The font name is " << metrics.GetFontName() << endl;
			cout << "The family font name is " << metrics.GetFontFamilyName() << endl;
			cout << "The font file path is " << metrics.GetFilePath() << endl;
			cout << "The font face index is " << metrics.GetFaceIndex() << endl;

			// Set the font as default font for drawing.
			// A font has to be set before you can draw text on
			// a PdfPainter.
			painter.TextState.SetFont(*font, 18);

			// You could set a different color than black to draw
			// the text.
			//
			painter.GraphicsState.SetNonStrokingColor(PdfColor(1, 0, 0)); // Black color

			// Actually draw the line "Hello World!" on to the PdfPage at
			// the position 2cm,2cm from the top left corner.
			// Please remember that PDF files have their origin at the
			// bottom left corner. Therefore we substract the y coordinate
			// from the page height.
			//
			// The position specifies the start of the baseline of the text.
			//
			// All coordinates in PoDoFo are in PDF units.
			painter.DrawText("ABCDEFGHIKLMNOPQRSTVXYZ", 56.69, page.GetRect().Height - 56.69);

			try
			{
				// Add also some non-ASCII characters (Cyrillic alphabet)
				painter.DrawText("АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЬЫЭЮЯ", 56.69, page.GetRect().Height - 80);
			}
			catch (PdfError &err)
			{
				if (err.GetCode() == PdfErrorCode::InvalidFontData)
					cout << "WARNING: The matched font \"" << metrics.GetFontName() << "\" doesn't support cyrillic" << endl;
			}

			// Tell PoDoFo that the page has been drawn completely.
			// This required to optimize drawing operations inside in PoDoFo
			// and has to be done whenever you are done with drawing a page.
			painter.FinishDrawing();

			// Set some additional information on the PDF file.
			document.GetMetadata().SetCreator(PdfString("examplahelloworld - A PoDoFo test application"));
			document.GetMetadata().SetAuthor(PdfString("Dominik Seichter"));
			document.GetMetadata().SetTitle(PdfString("Hello World"));
			document.GetMetadata().SetSubject(PdfString("Testing the PoDoFo PDF Library"));
			document.GetMetadata().SetKeywords(vector<string>({"Test", "PDF", "Hello World"}));

			// The last step is to close the document.
			document.Save(filename);
		}
		catch (PdfError &)
		{
			// All PoDoFo methods may throw exceptions
			// make sure that painter.FinishPage() is called
			// or who will get an assert in its destructor
			try
			{
				painter.FinishDrawing();
			}
			catch (...)
			{
				// Ignore errors this time
			}

			throw;
		}
	}
};

void initialize_example_module(ModuleInitializationLevel p_level)
{
	if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE)
	{
		return;
	}

	GDREGISTER_RUNTIME_CLASS(PDFPage);
	GDREGISTER_RUNTIME_CLASS(PDFLoader);
}

void uninitialize_example_module(ModuleInitializationLevel p_level)
{
	if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE)
	{
		return;
	}
}

extern "C"
{
	// Initialization.
	GDExtensionBool GDE_EXPORT example_library_init(GDExtensionInterfaceGetProcAddress p_get_proc_address, const GDExtensionClassLibraryPtr p_library, GDExtensionInitialization *r_initialization)
	{
		godot::GDExtensionBinding::InitObject init_obj(p_get_proc_address, p_library, r_initialization);

		init_obj.register_initializer(initialize_example_module);
		init_obj.register_terminator(uninitialize_example_module);
		init_obj.set_minimum_library_initialization_level(MODULE_INITIALIZATION_LEVEL_SCENE);

		return init_obj.init();
	}
}
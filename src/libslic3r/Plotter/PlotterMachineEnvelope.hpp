#ifndef slic3r_PlotterMachineEnvelope_hpp_
#define slic3r_PlotterMachineEnvelope_hpp_

#include <string>

namespace Slic3r { namespace Plotter {

// Conservative motion envelope for plotter calibration jogs. Values stay
// inside the physical bed with a small margin so a side-mounted pen cannot
// be driven into the frame. Homing rules are identical on the A1 series:
// never home with the pen mounted.
struct PlotterMachineEnvelope
{
    std::string printer_model; // "Bambu Lab A1" or "Bambu Lab A1 mini"
    double      bed_x  = 256.;
    double      bed_y  = 256.;
    double      bed_z  = 256.;
    double      min_x  = 0.;
    double      max_x  = 254.;
    double      min_y  = 0.;
    double      max_y  = 254.;
    double      max_z  = 246.;
    double      park_x = 128.;
    double      park_y = 128.;
    double      park_z = 30.;

    bool is_a1_mini() const;

    // Accepts a printer model name ("Bambu Lab A1"), a model id ("N2S" /
    // "N1") or a display string. Unknown machines default to the full-size
    // A1 envelope; A1 mini is selected only when the name/id identifies it.
    static PlotterMachineEnvelope for_printer(const std::string &model_or_id);
};

} } // namespace Slic3r::Plotter

#endif // slic3r_PlotterMachineEnvelope_hpp_

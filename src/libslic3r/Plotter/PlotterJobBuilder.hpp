#ifndef slic3r_PlotterJobBuilder_hpp_
#define slic3r_PlotterJobBuilder_hpp_

#include <string>

#include "PlotterGCodeGenerator.hpp"
#include "PlotterPath.hpp"
#include "PlotterToolProfile.hpp"

namespace Slic3r { namespace Plotter {

struct PlotterJob
{
    bool        ok = false;
    std::string error;
    std::string file_name;       // "<job name>.gcode.3mf"
    std::string plate_gcode;     // full HEADER + CONFIG + EXECUTABLE plate G-code
    std::string container;       // complete .gcode.3mf bytes, ready to upload
    int         estimated_seconds = 0;
    double      draw_length   = 0.;
    double      travel_length = 0.;
};

struct PlotterJobOptions
{
    // Insert a Bambu pause (M400 U1) after G90 so the pen can be mounted
    // after the printer's own start sequence. Used by file export, not by
    // the LAN Send path (that flow already requires a mounted pen).
    bool pause_for_pen_mount = false;
};

// Turns ordered pen strokes into a complete, uploadable A1 / A1 mini job.
//
// The A1-series firmware only executes a LAN job when the uploaded gcode.3mf
// looks like a genuine sliced project (see resources/plotter/README.md for
// the hardware findings): the plate G-code needs HEADER_BLOCK and
// CONFIG_BLOCK sections and the container needs the full metadata file set.
// This builder wraps PlotterGCodeGenerator's movement-only output in an
// honest header (real time estimate, so the printer's progress bar works),
// splices in the neutralized CONFIG_BLOCK for the calibrated printer, and
// swaps the result into the matching container template.
//
// The embedded G-code is re-validated with PlotterSafetyValidator as a final
// gate; building fails (rather than warns) on any violation.
class PlotterJobBuilder
{
public:
    // `resources_plotter_dir` must contain the A1 mini templates
    // (plate_config_block.txt, plot_container_template.gcode.3mf) and the
    // A1 templates (plate_config_block_a1.txt,
    // plot_container_template_a1.gcode.3mf).
    static PlotterJob build(const PlotPaths            &paths,
                            const PlotterToolProfile   &profile,
                            const std::string          &job_name,
                            const std::string          &resources_plotter_dir,
                            const PlotterJobOptions    &options = {});

    // True when this profile should use the full-size A1 templates.
    static bool uses_a1_resources(const PlotterToolProfile &profile);

    // Exposed for tests: header text for a generated job.
    static std::string make_header(const GCodeGenResult &gen, const PlotterToolProfile &profile,
                                   int estimated_seconds);

    // Estimate job duration from generator metrics (drawing + travel +
    // pen lifts + fixed firmware prep overhead).
    static int estimate_seconds(const GCodeGenResult &gen, const PlotterToolProfile &profile);
};

} } // namespace Slic3r::Plotter

#endif // slic3r_PlotterJobBuilder_hpp_

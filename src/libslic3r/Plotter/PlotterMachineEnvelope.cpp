#include "PlotterMachineEnvelope.hpp"

#include <algorithm>
#include <cctype>

namespace Slic3r { namespace Plotter {

namespace {

std::string lowered(std::string s)
{
    std::transform(s.begin(), s.end(), s.begin(), [](unsigned char c) { return char(std::tolower(c)); });
    return s;
}

bool looks_like_a1_mini(const std::string &raw)
{
    const std::string s = lowered(raw);
    return s == "n1" || s.find("a1 mini") != std::string::npos || s.find("a1m") != std::string::npos;
}

} // namespace

bool PlotterMachineEnvelope::is_a1_mini() const
{
    return looks_like_a1_mini(printer_model);
}

PlotterMachineEnvelope PlotterMachineEnvelope::for_printer(const std::string &model_or_id)
{
    PlotterMachineEnvelope env;
    if (looks_like_a1_mini(model_or_id)) {
        env.printer_model = "Bambu Lab A1 mini";
        env.bed_x = env.bed_y = env.bed_z = 180.;
        env.min_x = env.min_y = 0.;
        env.max_x = env.max_y = 178.;
        env.max_z             = 170.;
        env.park_x = env.park_y = 90.;
        env.park_z              = 30.;
        return env;
    }

    env.printer_model = "Bambu Lab A1";
    env.bed_x = env.bed_y = env.bed_z = 256.;
    env.min_x = env.min_y = 0.;
    env.max_x = env.max_y = 254.;
    env.max_z             = 246.;
    env.park_x = env.park_y = 128.;
    env.park_z              = 30.;
    return env;
}

} } // namespace Slic3r::Plotter

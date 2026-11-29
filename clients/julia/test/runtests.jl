using Test
include(joinpath(@__DIR__, "..", "src", "CommonsScholar.jl"))
using .CommonsScholar

@testset "CommonsScholar Julia SDK URL Builder" begin
    c = ScholarClient(base_url="https://scholar.askdavidc.ai/")
    u = build_url(c, "/api/ask"; params=["q" => "40 nm RRAM", "top" => "4"])
    @test u == "https://scholar.askdavidc.ai/api/ask?q=40%20nm%20RRAM&top=4"
    u2 = build_url(c, "/api/reference/omni-video-align"; params=["q" => "rram"])
    @test u2 == "https://scholar.askdavidc.ai/api/reference/omni-video-align?q=rram"
end

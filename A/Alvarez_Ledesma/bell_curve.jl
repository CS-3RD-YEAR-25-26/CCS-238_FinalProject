module BellCurve

export TARGET_MEAN, TARGET_SD, MIN_GRADE, MAX_GRADE, grades, mean_grade, sd_grade, normalize

# --- Configuration ---
const TARGET_MEAN = 85.0
const TARGET_SD = 10.0
const MIN_GRADE = 0.0
const MAX_GRADE = 100.0

# --- Sample Student Grades ---
const grades = [65.0, 72.0, 78.0, 80.0, 82.0, 85.0, 88.0, 90.0, 95.0, 98.0]

# --- Mean Calculation ---
mean_grade(x::AbstractVector{<:Real}) = sum(x) / length(x)

# --- Population Standard Deviation Calculation (matches APL's ÷ ⍴⍵) ---
function sd_grade(x::AbstractVector{<:Real})
    m = mean_grade(x)
    sqrt(sum((x .- m) .^ 2) / length(x))
end

# --- Bell-Curve Normalization Algorithm ---
function normalize(
    input_grades::AbstractVector{<:Real};
    target_mean::Real = TARGET_MEAN,
    target_sd::Real = TARGET_SD,
    min_grade::Real = MIN_GRADE,
    max_grade::Real = MAX_GRADE,
)
    μ = mean_grade(input_grades)
    σ = sd_grade(input_grades)

    if σ == 0
        return Float64.(input_grades)
    end

    z_scores = (input_grades .- μ) ./ σ
    adjusted = target_mean .+ target_sd .* z_scores

    # Limit grades to the configured range (APL's minGrade ⌈ maxGrade ⌊ adjusted)
    return clamp.(adjusted, min_grade, max_grade)
end

# --- Compute & Output ---
function print_report(input_grades::AbstractVector{<:Real} = grades)
    result = normalize(input_grades)

    println("BELL-CURVE NORMALIZATION & GRADE HANDLER")
    println("---------------------------------------")
    println("Original Grades:       ", join(input_grades, " "))
    println("Class Mean:            ", round(mean_grade(input_grades), digits=4))
    println("Class Standard Dev.:   ", round(sd_grade(input_grades), digits=4))
    println("Target Mean:           ", TARGET_MEAN)
    println("Target Standard Dev.:  ", TARGET_SD)
    println("---------------------------------------")
    println("Normalized Grades:")
    println(result)
end

end # module BellCurve

using .BellCurve
BellCurve.print_report()
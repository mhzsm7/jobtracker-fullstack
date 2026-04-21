import pdfplumber

SKILLS = ["python", "django", "flutter", "api", "sql", "firebase"]

def extract_text_from_pdf(file):
    text = ""
    with pdfplumber.open(file) as pdf:
        for page in pdf.pages:
            text += page.extract_text() or ""
    return text.lower()


def analyze_resume(file, job_description):
    resume_text = extract_text_from_pdf(file)

    matched = [skill for skill in SKILLS if skill in resume_text]
    missing = [skill for skill in SKILLS if skill not in resume_text]

    score = int((len(matched) / len(SKILLS)) * 100)

    return {
        "match_score": score,
        "matched_skills": matched,
        "missing_skills": missing
    }
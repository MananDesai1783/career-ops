#import "template.typ": *

#set page(
  margin: (
    left: 7mm,
    right: 7mm,
    top: 7mm,
    bottom: 7mm
  ),
)

#set text(size: 10.4pt)
#set par(spacing: 0.85em)
#set list(spacing: 0.52em)

#show: project.with(
  theme: rgb("#0F83C0"),
  name: "Manan Pranav Desai",
  contact: (
    contact(
      text: "manan.desai@rutgers.edu",
      link: "mailto:manan.desai@rutgers.edu"
    ),
    contact(
      text: "linkedin.com/in/mananpdesai",
      link: "https://linkedin.com/in/mananpdesai"
    ),
    contact(
      text: "manan-desai-portfoflio.netlify.app",
      link: "https://manan-desai-portfoflio.netlify.app"
    ),
    contact(
      text: "+1-973-510-4704",
      link: none
    ),
  ),
  main: (
    section(
      title: "Summary",
      content: (
        subSection(
          content: [
            Data analyst with *3+ years* of hands-on experience building end-to-end *SQL* & *Python* data pipelines, designing *Tableau*, Excel & *Power BI* dashboards, and automating analytics workflows. Proven track record improving decision-making speed by *40%* through automation. Skilled in A/B testing, KPI tracking, forecasting, and business intelligence.
          ],
        ),
      ),
    ),
    section(
      title: "Experience",
      content: (
        subSection(
          title: "Rutgers University",
          titleEnd: "United States",
          subTitle: "Data Analyst",
          subTitleEnd: "(Jan 2026 -- Present)",
          content: list(
            [Built and automated *Python* + *SQL* pipelines to clean and analyze *500K+* records weekly, reducing manual reporting time by *35%* and improving data accuracy through validation checks.],
            [Applied IBM SPSS and Claude Code to run statistical analyses and exploratory data reviews, generating insights that informed *3+* data-driven recommendations per quarter for business stakeholders.],
            [Prototyped a retrieval-augmented generation (RAG) workflow using LLMs to surface relevant documentation and FAQs, cutting average information lookup time by approx. *25%*.],
          ),
        ),
        subSection(
          title: "Quest Global CTO",
          titleEnd: "United States",
          subTitle: "Data Analysis Assistant",
          subTitleEnd: "(Jan 2025 -- Oct 2025)",
          content: list(
            [Developed *Python* scripts that automated data cleaning processes, reducing manual effort by *60%* and decreasing error rates in datasets containing *1M+* records.],
            [Built Excel dashboards leveraging Power Query, VBA, and EDA techniques to automate data workflows, reducing processing time by *40%* and increasing reporting accuracy across multiple project phases.],
          ),
        ),
        subSection(
          title: "Youbloom",
          titleEnd: "United States",
          subTitle: "Business Intelligence Analyst Intern",
          subTitleEnd: "(May 2024 -- Dec 2024)",
          content: list(
            [Automated data extraction with *SQL* scripts integrated in *Alteryx* workflows, reducing manual reporting time from 8 hours to under 2 hours daily and increasing report accuracy by *25%*.],
            [Orchestrated *150+* A/B test campaigns using Google Analytics, driving a *20%* increase in conversion rates and uncovering key insights that informed marketing strategies.],
            [Designed *15+* interactive *Tableau* and *Power BI* dashboards, reducing report generation time by *40%* and improving data-driven decision-making for *200+* non-technical stakeholders.],
          ),
        ),
        subSection(
          title: "Nintee",
          titleEnd: "India",
          subTitle: "Data Analyst",
          subTitleEnd: "(Oct 2022 -- May 2023)",
          content: list(
            [Constructed scalable ETL pipelines in *Python* and Apache *Spark* (*PySpark*) to process healthcare claims data, improving processing speed by *40%* and reducing analytics latency.],
            [Created interactive dashboards utilizing *Tableau* and D3.js, enabling real-time visualization of patient metrics and KPIs, leading to a *40%* reduction in reporting time and improved cross-functional collaboration.],
            [Conducted comprehensive audits of healthcare data systems, ensuring *100%* adherence to HIPAA regulations and reducing compliance violations by *30%* within the first year.],
          ),
        ),
        subSection(
          title: "IBM",
          titleEnd: "India",
          subTitle: "Data Analyst Intern",
          subTitleEnd: "(Jul 2022 -- Sep 2022)",
          content: list(
            [Led a team of 3 analysts in designing a robust *SQL* ETL pipeline within *Snowflake*, enhancing data processing efficiency by *40%* and reducing query runtimes by *25%*.],
            [Developed comprehensive *Power BI* dashboards and Excel data models to monitor *50+* KPIs, enabling real-time insights that improved stakeholder decision-making speed by *35%*.],
          ),
        ),
      ),
    ),
    section(
      title: "Education",
      content: (
        subSection(
          title: "Rutgers University",
          titleEnd: "United States",
          subTitle: "M.S. Information Systems, Data Science -- GPA 3.87/4.0",
          subTitleEnd: "(May 2025)",
          content: [],
        ),
        subSection(
          title: "University of Mumbai",
          titleEnd: "India",
          subTitle: "B.Tech Electronics Engineering, Honors in Data Analytics from IBM",
          subTitleEnd: "(May 2023)",
          content: [],
        ),
      ),
    ),
    section(
      title: "Skills",
      content: (
        subSection(
          content: [
            *Languages:* SQL, Python (NumPy, Pandas, Matplotlib, Scikit-learn), R, Excel (PivotTables, Power Query, VBA), Java\
            *Tools:* Tableau, Power BI (DAX), Looker Studio, Alteryx, Spark\
            *Databases & Cloud:* Snowflake, BigQuery, Redshift, PostgreSQL, MySQL, MongoDB, Azure Data Studio, AWS\
            *Tech/Soft Skills:* EDA, KPI Design, A/B Testing, Cohort/Funnel Analysis, Data Cleaning, Forecasting, Data Visualization, Agile/Scrum, Data Warehousing (Star/Snowflake Schema), Statistical Analysis, Data Manipulation, Data Mining
          ],
        ),
      ),
    ),
  ),
  sidebar: (),
)

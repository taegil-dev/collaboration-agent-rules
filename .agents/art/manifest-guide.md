# Manifest 기록 규칙

assets 배열에 에셋별 id, type, source_path, output_path, tool, model_version, prompt, seed, references, license, generation_date, dimensions_or_duration, validation, status를 기록한다. 미확인 값은 null로 표시하고 사유를 기록한다. 비밀값과 비공개 원문은 제외한다. 병렬 Worker는 개별 세션 기록을 작성하고 총괄이 manifest를 통합한다.

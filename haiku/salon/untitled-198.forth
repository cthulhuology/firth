create_list(:local_survey, 2, :active)
    create_list(:local_survey, 2, :completed)
    global_survey = LocalSurvey.active.first.global_survey
    create :rating_constraint, rate_from: 0, rate_to: 2, type: :quest_expiration, value: 5, global_survey: global_survey
    create :rating_constraint, rate_from: 2, rate_to: 10, type: :quest_expiration, value: 10, global_survey: global_survey

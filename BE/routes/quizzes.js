const express = require('express');
const router = express.Router();
const { readJSONFile } = require('../utils/fileHelper');

/**
 * GET /api/quizzes?user_id=X
 * Get all quizzes with user's progress summary
 * Returns: Array of quizzes with student results summary
 */
router.get('/quizzes', (req, res) => {
  try {
    const { user_id } = req.query;

    if (!user_id) {
      return res.status(400).json({ error: 'user_id query parameter is required' });
    }

    const quizzes = readJSONFile('quizzes.json');
    const results = readJSONFile('student_results.json');
    const userResults = results.filter(r => r.user_id === user_id);

    // Create a map of quiz_id to result for quick lookup
    const resultsMap = {};
    userResults.forEach(result => {
      resultsMap[result.quiz_id] = result;
    });

    // Map quizzes with their results
    const quizzesWithResults = quizzes.map(quiz => {
      const result = resultsMap[quiz.quiz_id];
      return {
        quiz_id: quiz.quiz_id,
        title: quiz.title,
        total_questions: quiz.questions.length,
        success_rate: result ? result.success_rate : null,
        correct_count: result ? result.correct_count : null,
        wrong_count: result ? result.wrong_count : null,
        completed: !!result
      };
    });

    res.json(quizzesWithResults);
  } catch (error) {
    console.error('Get quizzes error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * GET /api/quizzes/:quiz_id/questions
 * Get questions for a specific quiz (without right answers)
 * Returns: { quiz_id, title, questions: [{ question_id, question, test_answers }] }
 */
router.get('/quizzes/:quiz_id/questions', (req, res) => {
  try {
    const { quiz_id } = req.params;

    const quizzes = readJSONFile('quizzes.json');
    const quiz = quizzes.find(q => q.quiz_id === quiz_id);

    if (!quiz) {
      return res.status(404).json({ error: 'Quiz not found' });
    }

    // Remove right_answer from questions
    const questionsWithoutAnswers = quiz.questions.map(q => ({
      question_id: q.question_id,
      question: q.question,
      test_answers: q.test_answers
    }));

    res.json({
      quiz_id: quiz.quiz_id,
      title: quiz.title,
      questions: questionsWithoutAnswers
    });
  } catch (error) {
    console.error('Get quiz questions error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;

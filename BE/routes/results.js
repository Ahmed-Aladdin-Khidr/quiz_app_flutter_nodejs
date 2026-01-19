const express = require('express');
const router = express.Router();
const { readJSONFile } = require('../utils/fileHelper');

/**
 * GET /api/results/:quiz_id?user_id=X
 * Get detailed result for a specific quiz
 * Returns: { 
 *   success_rate, correct_count, wrong_count, total_questions,
 *   questions: [{ question, answers, right_answer }]
 * }
 */
router.get('/results/:quiz_id', (req, res) => {
  try {
    const { quiz_id } = req.params;
    const { user_id } = req.query;

    if (!user_id) {
      return res.status(400).json({ error: 'user_id query parameter is required' });
    }

    const quizzes = readJSONFile('quizzes.json');
    const studentResults = readJSONFile('student_results.json');
    const studentAnswers = readJSONFile('student_answers.json');

    // Find the quiz
    const quiz = quizzes.find(q => q.quiz_id === quiz_id);
    if (!quiz) {
      return res.status(404).json({ error: 'Quiz not found' });
    }

    // Find the result
    const result = studentResults.find(
      r => r.user_id === user_id && r.quiz_id === quiz_id
    );

    if (!result) {
      return res.status(404).json({ error: 'Result not found for this quiz and user' });
    }

    // Find user's answers
    const userAnswerEntry = studentAnswers.find(entry => entry.user_id === user_id);
    const quizAnswers = userAnswerEntry 
      ? userAnswerEntry.quizzes.find(q => q.quiz_id === quiz_id)
      : null;

    // Build detailed question results
    const questionsWithDetails = quiz.questions.map(question => {
      const userAnswer = quizAnswers 
        ? quizAnswers.answers.find(a => a.question_id === question.question_id)
        : null;

      return {
        question_id: question.question_id,
        question: question.question,
        answers: question.test_answers,
        right_answer: question.right_answer,
        user_answer: userAnswer ? userAnswer.answer_id : null
      };
    });

    res.json({
      quiz_id: result.quiz_id,
      success_rate: result.success_rate,
      correct_count: result.correct_count,
      wrong_count: result.wrong_count,
      total_questions: result.total_questions,
      questions: questionsWithDetails
    });
  } catch (error) {
    console.error('Get quiz result error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * GET /api/results?user_id=X
 * Get all quiz results for a user
 * Returns: Array of results with success_rate, correct_count, wrong_count, total_questions
 */
router.get('/results', (req, res) => {
  try {
    const { user_id } = req.query;

    if (!user_id) {
      return res.status(400).json({ error: 'user_id query parameter is required' });
    }

    const studentResults = readJSONFile('student_results.json');
    const userResults = studentResults.filter(r => r.user_id === user_id);

    res.json(userResults);
  } catch (error) {
    console.error('Get all results error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;

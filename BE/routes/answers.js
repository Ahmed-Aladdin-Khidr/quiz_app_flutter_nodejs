const express = require('express');
const router = express.Router();
const { readJSONFile, writeJSONFile } = require('../utils/fileHelper');

/**
 * POST /api/answers
 * Save student answers and generate student results
 * Body: { user_id: string, quiz_id: string, answers: [{ question_id: string, answer_id: string }] }
 * Returns: { success: boolean, result: { success_rate, correct_count, wrong_count, total_questions } }
 */
router.post('/answers', (req, res) => {
  try {
    const { user_id, quiz_id, answers } = req.body;

    if (!user_id || !quiz_id || !answers || !Array.isArray(answers)) {
      return res.status(400).json({ 
        error: 'user_id, quiz_id, and answers array are required' 
      });
    }

    // Read current data
    const quizzes = readJSONFile('quizzes.json');
    const studentAnswers = readJSONFile('student_answers.json');
    const studentResults = readJSONFile('student_results.json');

    // Find the quiz
    const quiz = quizzes.find(q => q.quiz_id === quiz_id);
    if (!quiz) {
      return res.status(404).json({ error: 'Quiz not found' });
    }

    // Validate that all questions are answered
    if (answers.length !== quiz.questions.length) {
      return res.status(400).json({ 
        error: `Expected ${quiz.questions.length} answers, got ${answers.length}` 
      });
    }

    // Calculate results
    let correctCount = 0;
    let wrongCount = 0;

    quiz.questions.forEach(question => {
      const userAnswer = answers.find(a => a.question_id === question.question_id);
      if (userAnswer && userAnswer.answer_id === question.right_answer) {
        correctCount++;
      } else {
        wrongCount++;
      }
    });

    const totalQuestions = quiz.questions.length;
    const successRate = Math.round((correctCount / totalQuestions) * 100);

    // Save student answers
    let userAnswerEntry = studentAnswers.find(entry => entry.user_id === user_id);
    
    if (!userAnswerEntry) {
      userAnswerEntry = { user_id, quizzes: [] };
      studentAnswers.push(userAnswerEntry);
    }

    // Update or add quiz answers for this user
    const quizAnswerIndex = userAnswerEntry.quizzes.findIndex(q => q.quiz_id === quiz_id);
    const quizAnswer = {
      quiz_id,
      answers: answers
    };

    if (quizAnswerIndex >= 0) {
      userAnswerEntry.quizzes[quizAnswerIndex] = quizAnswer;
    } else {
      userAnswerEntry.quizzes.push(quizAnswer);
    }

    // Save student answers - ensure write completes
    try {
      writeJSONFile('student_answers.json', studentAnswers);
    } catch (error) {
      console.error('Failed to save student answers:', error);
      return res.status(500).json({ error: 'Failed to save answers' });
    }

    // Save or update student results
    // Check if result already exists for this user and quiz
    const resultIndex = studentResults.findIndex(
      r => r.user_id === user_id && r.quiz_id === quiz_id
    );

    const result = {
      user_id,
      quiz_id,
      success_rate: successRate,
      correct_count: correctCount,
      wrong_count: wrongCount,
      total_questions: totalQuestions
    };

    if (resultIndex >= 0) {
      // Update existing result for the same quiz
      studentResults[resultIndex] = result;
      console.log(`Updated result for user ${user_id}, quiz ${quiz_id}`);
    } else {
      // Create new result if it doesn't exist
      studentResults.push(result);
      console.log(`Created new result for user ${user_id}, quiz ${quiz_id}`);
    }

    // Save student results - ensure write completes before responding
    try {
      writeJSONFile('student_results.json', studentResults);
    } catch (error) {
      console.error('Failed to save student results:', error);
      return res.status(500).json({ error: 'Failed to save results' });
    }

    // Send response only after both files are written
    res.json({
      success: true,
      result: {
        success_rate: successRate,
        correct_count: correctCount,
        wrong_count: wrongCount,
        total_questions: totalQuestions
      }
    });
  } catch (error) {
    console.error('Submit answers error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;

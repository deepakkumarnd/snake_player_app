class GamesController < ApplicationController

  DEFAULT_BOARD = { rows: 8, cols: 8 }.freeze

  before_action :set_game_id, except: [:index]
  def index
    # The agent decides the board size; its model is trained for one size only.
    config = SnakesGameService.board_config
    @agent_unavailable = config.nil?
    @game_board = SnakeBoard.empty_grid(**(config || DEFAULT_BOARD))
    @game_id = session[:game_id] = SecureRandom.uuid
  end

  def next_move
    board = SnakeBoard.from_array(params[:grid])
    service = SnakesGameService.new(@game_id, board, nil)
    direction = service.next_move
    render json: { direction: direction }
  end

  def feedback
    current_grid = SnakeBoard.from_array(params[:grid])
    prev_grid = SnakeBoard.from_array(params[:old_grid])
    service = SnakesGameService.new(@game_id, current_grid, prev_grid)
    service.feedback(params[:move], params[:outcome])
    render json: {}
  end

  def stats
    service = SnakesGameService.new(@game_id, nil, nil)
    @stats = service.stats
  end

  private

  def set_game_id
    @game_id = session[:game_id]
  end
end
